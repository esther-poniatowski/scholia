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
    @manual = Pathname(@folder).join("manual.tex")
    recommend(50)
    @out = StringIO.new
    @err = StringIO.new
  end

  def teardown
    FileUtils.remove_entry(@folder)
  end

  def gate(command = "check", runner: CommandRunner.new)
    CLI.new(look: @look, manual: @manual, runner: runner, out: @out, err: @err).run([command])
  end

  def recommend(share)
    @manual.write("\\scholiaclassicsetup{color/darken=#{share}}\n")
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
    assert_includes @err.string, "stale: src/scholia-classic-color-values.tex"
    assert_equal 0, gate("write")
    assert_equal 0, gate
    assert_includes @look.join("src/scholia-classic-color-values.tex").read, "086DDC"
  end

  def test_edited_layer_fails
    replace("src/scholia-classic-color-scholia.tex", "scholia-classic-hue-yellow", "scholia-classic-hue-gold")
    assert_equal 1, gate
    assert_includes @err.string, "stale: src/scholia-classic-color-scholia.tex"
  end

  def test_manual_recommends_the_measured_share
    assert_equal 0, CLI.new(look: @look, out: @out, err: @err).run(["check"]), @err.string
    assert_includes @out.string, "color/darken=50"
  end

  def test_undarkened_colours_fail
    recommend(0)
    assert_equal 1, gate
    assert_match(/tipicon on tipfill +1\.25:1  << under 3:1/, @err.string)
    assert_match(/tiptext100 on tipground8 +1\.33:1  << under 4\.5:1/, @err.string)
  end

  def test_text_below_the_floor_fails
    recommend(45)
    assert_equal 1, gate
    assert_match(/tiptext100 on tipground8 +4\.23:1  << under 4\.5:1/, @err.string)
  end

  def test_manual_without_a_share_stops_the_gate
    @manual.write("")
    assert_equal 2, gate
    assert_includes @err.string, "no recommended value of the key color/darken"
  end

  # A resource type colours the label of a typed page and the title of a resource index.
  def test_paler_resource_type_fails
    replace("palette/resources.palette.yml", "keypoint: {of: gold", "keypoint: {of: mist")
    assert_equal 1, gate("write")
    assert_match(/resourcekeypointtext100 on resourcekeypointground0 .*under 4\.5:1/, @err.string)
  end

  # The chapter of a typed page is a grey on white, and a stage of a diagram a grey on a tint.
  def test_paler_grey_text_fails
    replace("src/skins/scholia-classic-page.tex", "gray!70!white", "gray!5!white")
    assert_equal 1, gate
    assert_match(/greygray5 on greyground0 .*under 4\.5:1/, @err.string)
  end

  def test_darker_ground_of_a_grey_text_fails
    replace("src/skins/scholia-classic-sequence-diagram.tex", "fill = black!3 ", "fill = black!40 ")
    assert_equal 1, gate
    assert_match(/greyblack40 on greyground40 .*under 4\.5:1/, @err.string)
  end

  # The number of a past circle of the list stands on the fill of its style, on another line.
  def test_darker_fill_of_a_past_circle_fails
    replace("src/skins/scholia-classic-sequence-list.tex", "fill = black!10 ", "fill = black!60 ")
    assert_equal 1, gate
    assert_match(/greyblack70 on greyground60 .*under 4\.5:1/, @err.string)
  end

  # A past box of the diagram fills its ground with a tint of the colour of its stage.
  def test_darker_tint_behind_a_past_stage_fails
    replace("src/skins/scholia-classic-sequence-diagram.tex", "fill = #1!8 , draw = #1!40", "fill = #1!70 , draw = #1!40")
    assert_equal 1, gate
    assert_match(/greyblack60 on \w+ground70 .*under 4\.5:1/, @err.string)
  end

  def test_unreadable_ground_of_a_grey_text_stops_the_gate
    replace("src/skins/scholia-classic-sequence-diagram.tex", "fill = #1!8 , draw = #1!40", "fill = teal!8 , draw = #1!40")
    assert_equal 2, gate
    assert_includes @err.string, "scholia-classic-sequence-diagram.tex: the fill teal!8 of a grey text"
  end

  def test_unknown_grey_stops_the_gate
    replace("src/skins/scholia-classic-page.tex", "gray!70!white", "olive!70!white")
    assert_equal 2, gate
    assert_includes @err.string, "key not found: \"olive\""
  end

  def test_darker_title_ground_fails
    replace("src/skins/scholia-classic-titlebar.tex", "colbacktitle=#1!8", "colbacktitle=#1!60")
    assert_equal 1, gate
    assert_match(/text100 on \w+ground60 .*under 4\.5:1/, @err.string)
  end

  def test_unreadable_title_ground_stops_the_gate
    replace("src/skins/scholia-classic-titlebar.tex", "colbacktitle=#1!8", "colbacktitle=gray")
    assert_equal 2, gate
    assert_includes @err.string, "scholia-classic-titlebar.tex: the value gray of colbacktitle"
  end

  def test_paler_role_fails
    replace("palette/hues.palette.yml", "FADC12", "FFFFFF")
    assert_equal 1, gate("write")
    assert_match(/tiptext100 on tipground0 .*under 4\.5:1/, @err.string)
  end

  # The role example is black at 50 %, so its tint must enter the measure.
  def test_tinted_role_fails_when_its_tint_is_too_pale
    replace("palette/scholia.palette.yml", "example: {of: black, tint: 50", "example: {of: black, tint: 1")
    assert_equal 1, gate("write")
    assert_match(/exampletext100 on exampleground0 .*under 4\.5:1/, @err.string)
  end

  def test_unreadable_fill_stops_the_gate
    replace(MIXTURES, "{ #1 ! 25 }", "{ #1 ! 25 ! blue }")
    assert_equal 2, gate
    assert_includes @err.string, "no \\__scholia_classic_badge_fill:n"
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
