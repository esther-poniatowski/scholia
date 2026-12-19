# frozen_string_literal: true

require "open3"
require "pathname"
require "tmpdir"
require "yaml"

require_relative "scholia_records"

# The palette gate of scholia-classic. Chromata compiles the palette records of the look into
# LaTeX layers, and this gate rejects a layer that differs from its record.
#
# The gate also measures the icon of each role on its badge. The look mixes both colours from the
# colour of the role, and a palette record cannot express a mixture with black. Therefore, the gate
# reads the two mixtures in the look, computes their values for each role, and hands them to
# chromata-check in a temporary record.
module ScholiaPalette
  class Error < StandardError; end

  LOOK = ScholiaRecords::ROOT.join("scholia-classic")
  HUE_RECORD = "palette/hues.palette.yml"
  ROLE_RECORDS = %w[palette/scholia.palette.yml palette/paideia.palette.yml].freeze
  MIXTURES = "scholia-classic-colors.tex"
  # The minimum of WCAG 2.1 for a graphic that carries information (criterion 1.4.11).
  CONTRAST_FLOOR = 3.0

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

  # The colours of the badge of each role, as a hue record and a record that measures its pairs.
  class BadgeColours
    BUILTINS = { "black" => [0.0, 0.0, 0.0], "white" => [1.0, 1.0, 1.0] }.freeze

    def initialize(look)
      @look = look
    end

    # Writes the two records into the folder and returns the path of the one that holds the tests.
    def write(folder)
      folder.join("hues.palette.yml").write(YAML.dump(hue_record))
      folder.join("badges.palette.yml").tap { |path| path.write(YAML.dump(test_record)) }
    end

    private

    def hue_record
      fill = mixture("fill")
      shade = mixture("shade")
      tokens = roles.each_with_object({}) do |(role, colour), out|
        out["#{role}fill"] = token(mix(colour, *fill), "badge of the role #{role}")
        out["#{role}icon"] = token(mix(colour, *shade), "icon of the role #{role}")
      end
      { "_schema" => "chromata:palette@1", "level" => "hues",
        "layers" => { "badges" => { "gloss" => "badges of the roles", "tokens" => tokens } } }
    end

    def test_record
      pairs = roles.keys.map { |role| { "mark" => "#{role}icon", "ground" => "#{role}fill" } }
      { "_schema" => "chromata:palette@1", "level" => "style", "extends" => "hues.palette.yml",
        "roles" => { "ground" => { "of" => "white", "use" => "page" } },
        "tests" => { "ground" => "ground", "contrast_floor" => CONTRAST_FLOOR, "pairs" => pairs } }
    end

    def token(colour, use)
      { "value" => colour.map { |channel| format("%02X", (channel * 255).round) }.join, "use" => use }
    end

    # role => its channels in [0, 1].
    def roles
      @roles ||= ROLE_RECORDS.flat_map { |path| load(path).fetch("roles").to_a }.to_h do |role, binding|
        colour = hues.fetch(binding.fetch("of"))
        [role, binding.key?("tint") ? mix(colour, binding["tint"], "white") : colour]
      end
    end

    def hues
      @hues ||= load(HUE_RECORD).fetch("layers").values.map { |layer| layer.fetch("tokens") }.reduce(:merge)
                                .transform_values { |token| token.fetch("value").scan(/../).map { |c| c.hex / 255.0 } }
                                .merge(BUILTINS)
    end

    # The share and the second colour of one mixture of the look, such as `#1 ! 60 ! black`.
    def mixture(name)
      pattern = /^\\cs_new:Npn \\__scholia_classic_badge_#{name}:n #1 \{ #1 ! (\d+)(?: ! (black|white))? \}$/
      match = pattern.match(@look.join(MIXTURES).read)
      raise Error, "#{MIXTURES}: no mixture \\__scholia_classic_badge_#{name}:n of the form #1 ! <percentage> ! <black or white>" unless match

      [match[1].to_i, match[2] || "white"]
    end

    # The mixture that xcolor computes for <colour>!<share>!<other>.
    def mix(colour, share, other)
      colour.zip(BUILTINS.fetch(other)).map { |a, b| (a * share + b * (100 - share)) / 100.0 }
    end

    def load(path)
      YAML.safe_load(@look.join(path).read)
    end
  end

  class CLI
    USAGE = "Usage: scripts/palette check|write"

    def initialize(look: LOOK, runner: CommandRunner.new, out: $stdout, err: $stderr)
      @look = look
      @runner = runner
      @out = out
      @err = err
    end

    # Returns 0 when the layers and the badges pass, 1 when one fails, and 2 when the gate cannot run.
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
      passed = badges_pass? && layers
      @out.puts "palette: #{passed ? "layers current, badge icons at #{CONTRAST_FLOOR}:1 or more" : 'failed'}"
      passed ? 0 : 1
    end

    def badges_pass?
      Dir.mktmpdir do |folder|
        record = BadgeColours.new(@look).write(Pathname(folder))
        step(Pathname(folder), "chromata-check", "--root", ".", "--spec", record.basename.to_s)
      end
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
