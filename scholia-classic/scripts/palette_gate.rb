# frozen_string_literal: true

require "open3"
require "pathname"
require "tmpdir"
require "yaml"

require_relative "../../support/scholia_records"

# The palette gate of scholia-classic. Chromata compiles the palette records of the look into
# LaTeX layers, and this gate rejects a layer that differs from its record.
#
# The look draws some texts and icons in the colour of a role, in that of a resource type or in a
# grey, and the key color/darken of \scholiaclassicsetup mixes them with black. Its default keeps
# the colours, some of which are paler than the contrast minimum. The gate therefore measures the
# share of black that the manual recommends: it computes each mixture, which a palette record cannot
# express, and hands the pairs to chromata-check in temporary records.
module ScholiaPalette
  class Error < StandardError; end

  LOOK = ScholiaRecords::ROOT.join("scholia-classic")
  HUE_RECORD = "palette/hues.palette.yml"
  ROLE_RECORDS = %w[palette/scholia.palette.yml palette/paideia.palette.yml].freeze
  TYPE_RECORD = "palette/resources.palette.yml"
  MIXTURES = "src/scholia-classic-colors.tex"
  MANUAL = ScholiaRecords::ROOT.join("scholia-classic/docs/manual/scholia-classic.tex")
  SKINS = "src/skins/*.tex"
  # The minimum of WCAG 2.1 for a graphic that carries information (criterion 1.4.11).
  ICON_FLOOR = 3.0
  # The minimum of WCAG 2.1 for a text (criterion 1.4.3).
  TEXT_FLOOR = 4.5

  class CommandRunner
    # Returns the output of the command and whether it succeeded.
    def run(*command, chdir:)
      output, status = Open3.capture2e(*command, chdir: chdir.to_s)
      [output, status.success?]
    rescue Errno::ENOENT
      raise Error, "required command is unavailable: #{command.first}. The environment scholia-tools " \
                   "of environment.yml provides it; docs/guide/installation.md states its installation."
    end
  end

  # The colours that the look darkens by the given share of black, as one hue record and one record
  # of pairs per floor.
  class MixedColours
    BUILTINS = { "black" => [0.0, 0.0, 0.0], "white" => [1.0, 1.0, 1.0] }.freeze
    # The bases of the grey texts, with the colours that xcolor gives them.
    GREYS = { "black" => [0.0] * 3, "gray" => [0.5] * 3 }.freeze

    def initialize(look, share)
      @look = look
      @share = share
    end

    # Writes the records into the folder and returns the paths of those that hold the tests.
    def write(folder)
      folder.join("hues.palette.yml").write(YAML.dump(hue_record))
      { "icons" => [ICON_FLOOR, icon_pairs], "texts" => [TEXT_FLOOR, text_pairs] }.map do |name, (floor, pairs)|
        folder.join("#{name}.palette.yml").tap { |path| path.write(YAML.dump(test_record(floor, pairs))) }
      end
    end

    private

    def hue_record
      { "_schema" => "chromata:palette@1", "level" => "hues",
        "layers" => { "mixtures" => { "gloss" => "mixtures of the look", "tokens" => tokens } } }
    end

    def tokens
      out = roles.each_with_object({}) do |(role, colour), list|
        list["#{role}fill"] = token(mix(colour, badge_fill, "white"), "badge of the role #{role}")
        list["#{role}icon"] = token(darken(colour), "icon of the role #{role}")
      end
      roles.merge(types).each do |name, colour|
        texts.each do |tint, ground|
          out["#{name}text#{tint}"] = token(darken(mix(colour, tint, "white")), "text in the colour #{name}")
          out["#{name}ground#{ground}"] = token(mix(colour, ground, "white"), "ground of #{name}")
        end
      end
      greys.each do |base, tint, (kind, share)|
        out["grey#{base}#{tint}"] = token(darken(mix(GREYS.fetch(base), tint, "white")), "grey text")
        out["greyground#{share}"] = token(mix(BUILTINS["black"], share, "white"), "ground of a grey text")
        next unless kind == :tint

        roles.merge(types).each do |name, colour|
          out["#{name}ground#{share}"] = token(mix(colour, share, "white"), "ground of #{name}")
        end
      end
      out
    end

    def icon_pairs
      roles.keys.map { |role| { "mark" => "#{role}icon", "ground" => "#{role}fill" } }
    end

    def text_pairs
      roles.merge(types).keys.product(texts).map do |name, (tint, ground)|
        { "mark" => "#{name}text#{tint}", "ground" => "#{name}ground#{ground}" }
      end + grey_pairs
    end

    # A grey text on a tint of the colour of its instance is measured on that tint of each role and
    # of each resource type, and on the tint of black, the colour of an instance without one.
    def grey_pairs
      greys.flat_map do |base, tint, (kind, share)|
        grounds = ["greyground#{share}"]
        grounds += roles.merge(types).keys.map { |name| "#{name}ground#{share}" } if kind == :tint
        grounds.map { |ground| { "mark" => "grey#{base}#{tint}", "ground" => ground } }
      end.uniq
    end

    # The grey texts of the skins: the base of each grey, its share, and its ground, which
    # SkinSource reads.
    def greys
      @greys ||= @look.glob(SKINS).sort.flat_map { |path| SkinSource.new(path).greys }.uniq.sort
    end

    # The shares of the colour in each text and in its ground. A skin gives both for a title; the
    # other texts take the plain colour on white.
    def texts
      @texts ||= @look.glob(SKINS).sort.flat_map do |path|
        tints = shares(path, "scholia-classic title color")
        grounds = shares(path, "colbacktitle")
        tints.product(grounds.empty? ? [0] : grounds)
      end.push([100, 0]).uniq.sort
    end

    # The shares that a skin gives to a key, as #1, white, #1!<share> or #1!<share>!white.
    def shares(path, key)
      path.read.scan(/^[^%\n]*\b#{key}=([^,\n]*)/).flatten.uniq.map do |value|
        case value
        when "white" then 0
        when "#1" then 100
        when /\A#1!(\d+)(?:!white)?\z/ then Regexp.last_match(1).to_i
        else raise Error, "#{path.basename}: the value #{value} of #{key} is not a tint of #1"
        end
      end
    end

    def test_record(floor, pairs)
      { "_schema" => "chromata:palette@1", "level" => "style", "extends" => "hues.palette.yml",
        "roles" => { "ground" => { "of" => "white", "use" => "page" } },
        "tests" => { "ground" => "ground", "contrast_floor" => floor, "pairs" => pairs } }
    end

    def token(colour, use)
      { "value" => colour.map { |channel| format("%02X", (channel * 255).round) }.join, "use" => use }
    end

    # role => its channels in [0, 1].
    def roles
      @roles ||= ROLE_RECORDS.map { |path| bindings(path) }.reduce(:merge)
    end

    # The colours of the resource types, whose names repeat those of some roles.
    def types
      @types ||= bindings(TYPE_RECORD).transform_keys { |type| "resource#{type}" }
    end

    def bindings(path)
      load(path).fetch("roles").transform_values do |binding|
        colour = hues.fetch(binding.fetch("of"))
        binding.key?("tint") ? mix(colour, binding["tint"], "white") : colour
      end
    end

    def hues
      @hues ||= load(HUE_RECORD).fetch("layers").values.map { |layer| layer.fetch("tokens") }.reduce(:merge)
                                .transform_values { |token| token.fetch("value").scan(/../).map { |c| c.hex / 255.0 } }
                                .merge(BUILTINS)
    end

    # The share of the colour in the fill of a badge.
    def badge_fill
      @badge_fill ||= Integer(@look.join(MIXTURES).read[/^\\cs_new:Npn \\__scholia_classic_badge_fill:n #1 \{ #1 ! (\d+) \}$/, 1] ||
        raise(Error, "#{MIXTURES}: no \\__scholia_classic_badge_fill:n of the form #1 ! <percentage>"))
    end

    def darken(colour)
      mix(colour, 100 - @share, "black")
    end

    # The mixture that xcolor computes for <colour>!<share>!<other>.
    def mix(colour, share, other)
      colour.zip(BUILTINS.fetch(other)).map { |a, b| (a * share + b * (100 - share)) / 100.0 }
    end

    def load(path)
      YAML.safe_load(@look.join(path).read)
    end
  end

  # The option groups of a skin, read without its comments. A grey text takes the ground of the
  # group that holds it as the value of a key: the key fill of that group, as white, black!<share>,
  # #1 or #1!<share>. A group without the key fill, and a text outside every group of keys, set the
  # text on the page, which is white.
  class SkinSource
    DARKEN = /\\__scholia_classic_darken:n \{ (\w+)!(\d+)!white \}/
    KEY = %r{\A\s*[\w~ /.-]+?\s*=}
    FILL = /\A\s*fill\s*=\s*(\S+)\s*\z/

    def initialize(path)
      @path = path
      @text = path.read.gsub(/(?<!\\)%.*$/) { |comment| " " * comment.length }
    end

    # [base, share, ground] for each grey text, the ground as [:grey, share of black] or
    # [:tint, share of the colour of the instance].
    def greys
      @text.to_enum(:scan, DARKEN).map do
        match = Regexp.last_match
        [match[1], match[2].to_i, ground(match.begin(0))]
      end
    end

    private

    def ground(position)
      groups.select { |open, close| open < position && position < close }
            .sort_by { |open, close| close - open }
            .each do |open, close|
        list = entries(open + 1, close)
        entry = list.find { |from, to| from <= position && position < to }
        return fill(list) if entry && @text[entry.first...position].match?(KEY)
      end
      [:grey, 0]
    end

    # The ground that the key fill of the entries gives.
    def fill(list)
      value = list.map { |from, to| @text[from...to][FILL, 1] }.compact.first
      case value
      when nil, "white" then [:grey, 0]
      when /\Ablack!(\d+)\z/ then [:grey, Regexp.last_match(1).to_i]
      when "#1" then [:tint, 100]
      when /\A#1!(\d+)\z/ then [:tint, Regexp.last_match(1).to_i]
      else raise Error, "#{@path.basename}: the fill #{value} of a grey text is not white, black!<share> or a tint of #1"
      end
    end

    # The pairs of positions of the groups in braces, and of the groups in brackets that close
    # within their brace group.
    def groups
      @groups ||= [].tap do |found|
        stack = []
        @text.each_char.with_index do |char, index|
          next if index.positive? && @text[index - 1] == "\\"

          case char
          when "{", "[" then stack.push([char, index])
          when "]" then found << [stack.pop.last, index] if stack.last&.first == "["
          when "}"
            stack.pop while stack.last&.first == "["
            found << [stack.pop.last, index] if stack.any?
          end
        end
      end
    end

    # The entries of the text between both positions, split at its commas outside every group.
    def entries(from, to)
      depth = 0
      start = from
      list = []
      (from...to).each do |index|
        case @text[index]
        when "{", "[" then depth += 1
        when "}", "]" then depth -= 1
        when ","
          next unless depth.zero?

          list << [start, index]
          start = index + 1
        end
      end
      list << [start, to]
    end
  end

  class CLI
    USAGE = "Usage: scholia-classic/scripts/palette check|write"

    def initialize(look: LOOK, manual: MANUAL, runner: CommandRunner.new, out: $stdout, err: $stderr)
      @look = look
      @manual = manual
      @runner = runner
      @out = out
      @err = err
    end

    # Returns 0 when the layers and the mixtures pass, 1 when one fails, and 2 when the gate cannot run.
    def run(arguments)
      case arguments
      when ["check"] then gate(["--check"])
      when ["write"] then gate([])
      else
        @err.puts USAGE
        2
      end
    rescue Error, KeyError, Psych::SyntaxError, SystemCallError => e
      @err.puts "palette: #{e.message}"
      2
    end

    private

    def gate(build_options)
      layers = step(@look, "chromata-build", "--root", ".", "--config", "chromata.yml", *build_options)
      passed = mixtures_pass? && layers
      @out.puts "palette: #{passed ? "layers current; with color/darken=#{share}, icons at #{ICON_FLOOR}:1 and texts at #{TEXT_FLOOR}:1 or more" : 'failed'}"
      passed ? 0 : 1
    end

    def mixtures_pass?
      Dir.mktmpdir do |folder|
        MixedColours.new(@look, share).write(Pathname(folder)).map do |record|
          step(Pathname(folder), "chromata-check", "--root", ".", "--spec", record.basename.to_s)
        end.all?
      end
    end

    # The share of black that the manual recommends.
    def share
      @share ||= Integer(@manual.read[/\\scholiaclassicsetup\{color\/darken=(\d+)\}/, 1] ||
        raise(Error, "#{@manual.basename}: no recommended value of the key color/darken"))
    end

    # Prints the output of a command only when the command fails or writes a layer.
    def step(folder, *command)
      output, success = @runner.run(*command, chdir: folder)
      @err.puts output unless success
      @out.puts output.lines.grep(/\Awrote /) if success
      success
    end
  end
end
