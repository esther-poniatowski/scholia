# frozen_string_literal: true

require "minitest/autorun"
require "pathname"
require "tmpdir"

require_relative "../scholia_records"

class ScholiaRecordsTest < Minitest::Test
  include ScholiaRecords

  PACKAGES = %w[semeia scholia paideia scholia-classic].freeze
  CARD = "  - id: skin-card\n    layer: skins\n    owns: block skin with a floating label\n    paths:\n" \
         "      - src/skins/scholia-classic-card.tex\n"

  # Loads the target record that a temporary package folder holds with these targets.
  def units_from(targets)
    Dir.mktmpdir do |directory|
      root = Pathname.new(directory)
      root.join("tests").mkpath
      root.join(TargetUnits::RECORD).write("schema: 1\ntargets:\n#{targets}", encoding: "UTF-8")
      return TargetUnits.load(root)
    end
  end

  def test_yaml_loader_rejects_duplicate_keys
    Dir.mktmpdir do |directory|
      path = Pathname.new(directory).join("duplicate.yaml")
      path.write("schema: 1\nschema: 2\n")
      error = assert_raises(Error) { YamlFile.load(path) }
      assert_includes error.message, "repeats YAML key"
    end
  end

  def test_record_reads_utf8_whatever_the_locale
    previous = Encoding.default_external
    Encoding.default_external = Encoding::US_ASCII
    units = units_from(CARD.sub("scholia-classic-card.tex", "card–skin.tex"))
    assert_equal ["src/skins/card–skin.tex"], units.target("skin-card").paths
  ensure
    Encoding.default_external = previous
  end

  def test_record_rejects_malformed_targets
    {
      CARD.sub("id: skin-card", "id: Skin_Card") => "unstable target identifier",
      CARD.sub("layer: skins", "layer: looks") => "unknown layer",
      CARD.sub("    layer:", "    fixture: test-cards.tex\n    layer:") => "unknown key(s): fixture",
      CARD.sub(/    owns: .*\n/, "") => "lacks key(s): owns",
      CARD.sub("      - src/skins/", "      - /src/skins/") => "relative to the package folder",
      CARD.sub("      - src/skins/", "      - ../scholia/src/skins/") => "relative to the package folder",
      CARD.sub(/    paths:\n.*\n/, "    paths: []\n") => "paths must be a nonempty list",
      "#{CARD}    static-gate: true\n" => "static-gate must be a mapping",
      "#{CARD}#{CARD}" => "repeat identifier(s): skin-card",
      "" => "targets must be a list"
    }.each do |targets, message|
      error = assert_raises(Error) { units_from(targets) }
      assert_includes error.message, message
    end
  end

  def test_record_matches_path_patterns_relative_to_the_package_folder
    units = units_from("  - id: scholia-strings\n    layer: features\n    owns: string table\n    paths:\n" \
                       "      - src/i18n/scholia-strings-*.tex\n")
    assert_equal "scholia-strings", units.target_for("src/i18n/scholia-strings-fr.tex").id
    assert_nil units.target_for("src/i18n/extra/scholia-strings-fr.tex")
    assert_nil units.target_for("scholia/src/i18n/scholia-strings-fr.tex")
  end

  def test_join_rejects_an_identifier_held_by_two_packages
    error = assert_raises(Error) { TargetUnits.join([units_from(CARD), units_from(CARD)]) }
    assert_includes error.message, "repeat identifier(s): skin-card"
  end

  # Each path pattern of each package record names at least one file of its package.
  def test_each_package_record_loads_and_names_existing_files
    PACKAGES.each do |package|
      root = ROOT.join(package)
      files = Dir.glob("**/*", base: root.to_s).select { |path| root.join(path).file? }
      TargetUnits.load(root).targets.each do |target|
        target.paths.each do |pattern|
          assert(files.any? { |path| File.fnmatch?(pattern, path, File::FNM_PATHNAME) }, "#{package}: #{target.id}: #{pattern}")
        end
      end
    end
    assert_equal "core", TargetUnits.load(ROOT.join("scholia")).target("core-keys").layer
  end
end
