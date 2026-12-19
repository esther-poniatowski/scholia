# frozen_string_literal: true

require "open3"
require "pathname"
require "yaml"

require_relative "scholia_records"

# The palette gate of scholia-classic. Chromata compiles the palette records of the look into
# LaTeX layers and measures the contrast of its badges. This gate runs both commands, and checks
# the two facts that Chromata cannot read:
#
# - each role of the records is measured on the badge of its card;
# - the tint of the measured badges is the tint that the card skin draws.
module ScholiaPalette
  class Error < StandardError; end

  LOOK = ScholiaRecords::ROOT.join("scholia-classic")
  ROLE_RECORDS = %w[palette/scholia.palette.yml palette/paideia.palette.yml].freeze
  BADGE_RECORD = "palette/badges.palette.yml"
  CARD_SKIN = "skins/scholia-classic-card.tex"
  # The fill of the badge node in the card skin, such as `semeia~badge = { color = #1 ! 25`.
  BADGE_FILL = /semeia~badge\s*=\s*\{\s*color\s*=\s*#1\s*!\s*(\d+)/.freeze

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

  # The badges that the contrast record measures, against the roles and the card skin.
  class BadgeRecord
    def initialize(look)
      @look = look
    end

    def problems
      unmeasured = roles.reject { |role| measured.key?(role) }
      out = unmeasured.map { |role| "#{BADGE_RECORD}: the role #{role} has no pair" }
      out + measured.reject { |_, tint| tint == drawn_tint }.map do |role, tint|
        "#{BADGE_RECORD}: the badge of #{role} has the tint #{tint.inspect}, and #{CARD_SKIN} draws #{drawn_tint}"
      end
    end

    private

    def load(path)
      YAML.safe_load(@look.join(path).read)
    end

    def roles
      ROLE_RECORDS.flat_map { |path| load(path).fetch("roles").keys }
    end

    # role => tint of its badge. A pair counts only when its ground is a tint of its own mark.
    def measured
      @measured ||= begin
        record = load(BADGE_RECORD)
        pairs = record.fetch("tests").fetch("pairs")
        pairs.each_with_object({}) do |pair, out|
          ground = record.fetch("roles").fetch(pair.fetch("ground"), {})
          out[pair.fetch("mark")] = ground["tint"] if ground["of"] == pair.fetch("mark")
        end
      end
    end

    def drawn_tint
      @drawn_tint ||= begin
        tints = @look.join(CARD_SKIN).read.scan(BADGE_FILL).flatten.map(&:to_i)
        raise Error, "#{CARD_SKIN}: expected one badge fill, found #{tints.length}" unless tints.length == 1

        tints.first
      end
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
      layers = step("chromata-build", "--root", ".", "--config", "chromata.yml", *build_options)
      contrast = step("chromata-check", "--root", ".", "--spec", BADGE_RECORD)
      problems = BadgeRecord.new(@look).problems
      problems.each { |problem| @err.puts "palette: #{problem}" }
      passed = layers && contrast && problems.empty?
      @out.puts "palette: #{passed ? 'layers current, badges above the floor' : 'failed'}"
      passed ? 0 : 1
    end

    # Prints the output of a command only when the command fails or writes a layer.
    def step(*command)
      output, success = @runner.run(*command, chdir: @look)
      @err.puts output unless success
      @out.puts output.lines.grep(/\Awrote /) if success
      success
    end
  end
end
