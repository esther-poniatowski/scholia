# frozen_string_literal: true

require "minitest/autorun"
require "pathname"
require "tmpdir"

require_relative "../scripts/scholia_records"

class ScholiaRecordsTest < Minitest::Test
  include ScholiaRecords

  CURRENT_TABLE = "| Current file | Targets |\n| --- | --- |\n| `scholia.sty` | `scholia-entry` |\n\n"
  TARGET_HEADER = "| Target identifier | Layer | Target path |\n| --- | --- | --- |\n"

  def inventory_from(target_rows)
    Dir.mktmpdir do |directory|
      path = Pathname.new(directory).join("inventory.md")
      path.write("#{CURRENT_TABLE}#{TARGET_HEADER}#{target_rows}\n", encoding: "UTF-8")
      return SourceInventory.load(path)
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

  def test_inventory_reads_utf8_whatever_the_locale
    previous = Encoding.default_external
    Encoding.default_external = Encoding::US_ASCII
    inventory = inventory_from("| `skin-card` | skins | `scholia-classic/skins/card–skin.tex` |")
    assert_equal ["skin-card"], inventory.targets.map(&:id)
  ensure
    Encoding.default_external = previous
  end

  def test_inventory_rejects_malformed_target_rows
    {
      "| missing-code-span | skins | `a.tex` |" => "unstable target identifier",
      "| `skin-card` | looks | `a.tex` |" => "unknown layer",
      "| `skin-card` | skins |" => "table row has 2 cells",
      "" => "holds no target unit"
    }.each do |rows, message|
      error = assert_raises(Error) { inventory_from(rows) }
      assert_includes error.message, message
    end
  end

  def test_inventory_matches_target_path_patterns
    inventory = inventory_from("| `scholia-strings` | features | `scholia/i18n/strings-*.tex` |")
    assert_equal "scholia-strings", inventory.target_for("scholia/i18n/strings-fr.tex").id
    assert_nil inventory.target_for("scholia/i18n/extra/strings-fr.tex")
    assert inventory.current_file?("scholia.sty")
  end

  def test_repository_inventory_loads
    inventory = SourceInventory.load
    assert_equal "core", inventory.target("core-keys").layer
    assert inventory.current_file?("scholia.sty")
  end
end
