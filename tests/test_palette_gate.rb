# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "pathname"
require "stringio"
require "tmpdir"

require_relative "../scripts/palette_gate"

# The tests run Chromata on a copy of the classic look, so they need its commands on the path.
class PaletteGateTest < Minitest::Test
  include ScholiaPalette

  def setup
    @folder = Dir.mktmpdir
    FileUtils.cp_r(LOOK.to_s, @folder)
    @look = Pathname(@folder).join("scholia-classic")
    @out = StringIO.new
    @err = StringIO.new
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def gate(command = "check", runner: CommandRunner.new)
    CLI.new(look: @look, runner: runner, out: @out, err: @err).run([command])
  end

  def replace(path, from, to)
    file = @look.join(path)
    text = file.read
    assert_includes text, from
    file.write(text.sub(from, to))
  end

  def test_committed_records_pass
    assert_equal 0, gate, @err.string
  end

  def test_stale_layer_fails_and_write_refreshes_it
    replace("palette/hues.palette.yml", "086DDD", "086DDC")
    assert_equal 1, gate
    assert_includes @err.string, "stale: scholia-classic-color-values.tex"
    assert_equal 0, gate("write")
    assert_equal 0, gate
    assert_includes @look.join("scholia-classic-color-values.tex").read, "086DDC"
  end

  def test_edited_layer_fails
    replace("scholia-classic-color-scholia.tex", "scholia-classic-hue-yellow", "scholia-classic-hue-gold")
    assert_equal 1, gate
    assert_includes @err.string, "stale: scholia-classic-color-scholia.tex"
  end

  def test_icon_below_the_floor_fails
    replace(MIXTURES, "#1 ! 60 ! black", "#1 ! 70 ! black")
    assert_equal 1, gate
    assert_match(/tipicon on tipfill +2\.58:1  << under 3:1/, @err.string)
  end

  def test_paler_role_fails
    replace("palette/hues.palette.yml", "FADC12", "FFFFFF")
    assert_equal 1, gate("write")
    assert_match(/tipicon on tipfill .*under 3:1/, @err.string)
  end

  # The role example is black at 50 %, so its tint must enter the measure.
  def test_tinted_role_fails_when_its_tint_is_too_pale
    replace("palette/scholia.palette.yml", "example: {of: black, tint: 50", "example: {of: black, tint: 1")
    assert_equal 1, gate("write")
    assert_match(/exampleicon on examplefill .*under 3:1/, @err.string)
  end

  def test_unreadable_mixture_stops_the_gate
    replace(MIXTURES, "#1 ! 60 ! black", "#1 ! 60 ! blue")
    assert_equal 2, gate
    assert_includes @err.string, "no mixture \\__scholia_classic_badge_shade:n"
  end

  def test_absent_chromata_stops_the_gate
    path = ENV["PATH"]
    ENV["PATH"] = @folder
    assert_equal 2, gate
    assert_includes @err.string, "required command is unavailable: chromata-build"
  ensure
    ENV["PATH"] = path
  end

  def test_unknown_command_prints_the_usage
    assert_equal 2, gate("build")
    assert_includes @err.string, "Usage"
  end
end
