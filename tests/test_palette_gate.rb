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

  def test_paler_role_fails
    replace("palette/hues.palette.yml", "FADC12", "FAE312")
    assert_equal 1, gate("write")
    assert_includes @err.string, "under 1.25:1"
  end

  def test_tint_of_the_skin_must_match
    replace(CARD_SKIN, "color = #1 ! 25", "color = #1 ! 30")
    assert_equal 1, gate
    assert_includes @err.string, "draws 30"
  end

  def test_role_without_a_pair_fails
    replace(BADGE_RECORD, "    - {mark: tip, ground: tipbadge}\n", "")
    assert_equal 1, gate
    assert_includes @err.string, "the role tip has no pair"
  end

  def test_pair_on_the_badge_of_another_role_fails
    replace(BADGE_RECORD, "{mark: tip, ground: tipbadge}", "{mark: tip, ground: notationbadge}")
    assert_equal 1, gate
    assert_includes @err.string, "the role tip has no pair"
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
