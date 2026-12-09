# frozen_string_literal: true

require "minitest/autorun"
require "pathname"
require "stringio"
require "tmpdir"

require_relative "../scripts/visual_baseline"

class VisualBaselineTest < Minitest::Test
  include ScholiaVisualBaseline

  def test_supported_ruby_runtime
    assert Gem::Version.new(RUBY_VERSION) >= Gem::Version.new("2.6")
  end

  def draft_data
    {
      "schema" => 1,
      "fixture" => "tests/test-cards.tex",
      "dpi" => 144,
      "images" => [
        {
          "page" => 1,
          "path" => "page-001.png",
          "target-units" => ["skin-card"]
        }
      ]
    }
  end

  def record_path(name = "test")
    BASELINE_ROOT.join(name, "article", "baseline.yaml")
  end

  def test_yaml_loader_rejects_duplicate_keys
    Dir.mktmpdir do |directory|
      path = Pathname.new(directory).join("duplicate.yaml")
      path.write("schema: 1\nschema: 2\n")
      error = assert_raises(Error) { YamlFile.load(path) }
      assert_includes error.message, "repeats YAML key"
    end
  end

  def test_record_rejects_unknown_schema_key
    data = draft_data.merge("unexpected" => true)
    error = assert_raises(Error) { BaselineRecord.new(record_path, data, capture: true) }
    assert_includes error.message, "unknown key"
  end

  def test_record_rejects_path_traversal
    data = draft_data.merge("fixture" => "../outside.tex")
    error = assert_raises(Error) { BaselineRecord.new(record_path, data, capture: true) }
    assert_includes error.message, "parent traversal"
  end

  def test_candidate_data_uses_the_logical_record_path
    complete = draft_data.merge(
      "toolchain" => {
        "ruby" => "ruby",
        "psych" => "psych",
        "latexmk" => "latexmk",
        "engine" => "pdflatex",
        "texlive" => "texlive",
        "page-inspector" => "pdfinfo",
        "rasterizer" => "pdftoppm",
        "comparator" => "magick",
        "external-tex-inputs-sha256" => "0" * 64
      },
      "images" => [draft_data.fetch("images").first.merge("sha256" => "0" * 64)]
    )
    record = BaselineRecord.new(record_path, complete)
    assert_equal record_path, record.path
    assert record.complete?
  end

  def test_toolchain_rejects_version_mismatch
    expected = {"engine" => "pdfTeX expected"}
    actual = {"engine" => "pdfTeX current"}
    error = assert_raises(Error) { Toolchain.new.verify!(expected, actual) }
    assert_includes error.message, "toolchain mismatch for engine"
  end

  def test_coverage_rejects_non_string_evidence
    Dir.mktmpdir do |directory|
      path = Pathname.new(directory).join("coverage.yaml")
      path.write("schema: 1\ntargets:\n  - id: package-entry\n    gate: behavior\n    evidence: 3\n    reason: Missing text.\n")
      error = assert_raises(Error) { CoverageRegistry.load(path) }
      assert_includes error.message, "evidence must be a nonempty string"
    end
  end

  def registry_from(yaml_text)
    Dir.mktmpdir do |directory|
      path = Pathname.new(directory).join("coverage.yaml")
      path.write(yaml_text)
      return CoverageRegistry.load(path)
    end
  end

  def pending_registry
    registry_from(
      "schema: 1\ntargets:\n  - id: skin-card\n    gate: visual\n" \
      "  - id: package-plain\n    gate: visual\n    pending: slice-plain\n"
    )
  end

  def audit(covered_ids:, open_task_ids: ["slice-plain"], registry: pending_registry)
    CoverageAudit.new(
      registry: registry,
      inventory_ids: %w[skin-card package-plain],
      covered_ids: covered_ids,
      open_task_ids: open_task_ids
    ).verify!
  end

  def test_coverage_rejects_pending_task_on_nonvisual_target
    error = assert_raises(Error) do
      registry_from(
        "schema: 1\ntargets:\n  - id: package-entry\n    gate: behavior\n" \
        "    evidence: the smoke test\n    reason: Loads modules.\n    pending: slice-plain\n"
      )
    end
    assert_includes error.message, "unknown key(s): pending"
  end

  def test_task_list_keeps_only_open_top_level_tasks
    text = "- [ ] **slice-plain:** Build it.\n  - [ ] **nested-task:** Not a task.\n- [x] **done-task:** Done. \n- [ ] A task without identifier.\n"
    assert_equal ["slice-plain"], TaskList.parse(text.each_line)
  end

  def test_text_readers_ignore_the_locale_encoding
    previous = Encoding.default_external
    Dir.mktmpdir do |directory|
      tasks = Pathname.new(directory).join("TODO.md")
      tasks.write("- [x] **done-task:** Done. \u2705 2026-12-07\n- [ ] **slice-plain:** Build it.\n", encoding: "UTF-8")
      inventory = Pathname.new(directory).join("inventory.md")
      inventory.write("| Target identifier | Target unit |\n| --- | --- |\n| `skin-card` | card \u2013 skin |\n\n", encoding: "UTF-8")
      Encoding.default_external = Encoding::US_ASCII
      assert_equal ["slice-plain"], TaskList.open_task_ids(tasks)
      assert_equal ["skin-card"], Inventory.target_ids(inventory)
    end
  ensure
    Encoding.default_external = previous
  end

  def test_audit_accepts_pending_target_of_open_task
    assert_equal({ "package-plain" => "slice-plain" }, audit(covered_ids: ["skin-card"]))
  end

  def test_audit_rejects_pending_target_of_closed_task
    error = assert_raises(Error) { audit(covered_ids: ["skin-card"], open_task_ids: []) }
    assert_includes error.message, "package-plain (slice-plain)"
  end

  def test_audit_rejects_pending_target_with_images
    error = assert_raises(Error) { audit(covered_ids: %w[skin-card package-plain]) }
    assert_includes error.message, "remove their pending task: package-plain"
  end

  def test_audit_rejects_visual_target_without_images_or_task
    registry = registry_from(
      "schema: 1\ntargets:\n  - id: skin-card\n    gate: visual\n  - id: package-plain\n    gate: visual\n"
    )
    error = assert_raises(Error) { audit(covered_ids: ["skin-card"], registry: registry) }
    assert_includes error.message, "lack committed images: package-plain"
  end

  def test_inventory_rejects_malformed_target_row
    text = "| Target identifier | Target unit |\n| --- | --- |\n| missing-code-span | unit |\n\n"
    error = assert_raises(Error) { Inventory.parse(text.each_line) }
    assert_includes error.message, "malformed source-inventory target row"
  end

  def test_external_input_digest_ignores_repository_source
    Dir.mktmpdir do |directory|
      root = Pathname.new(directory)
      external = root.join("external.sty")
      external.write("external dependency")
      first = root.join("first.fls")
      second = root.join("second.fls")
      first.write("INPUT #{ROOT.join('scholia.sty')}\nINPUT #{external}\n")
      second.write("INPUT #{ROOT.join('base/scholia-style.sty')}\nINPUT #{external}\n")
      runner = Object.new
      runner.define_singleton_method(:run!) { |*_args| ["#{root}\n", ""] }
      builder = Builder.new(runner)
      first_digest = builder.send(:tex_inputs_digest, first, root.join("build"))
      second_digest = builder.send(:tex_inputs_digest, second, root.join("build"))
      assert_equal first_digest, second_digest
    end
  end

  def test_baseline_image_rejects_symbolic_link
    Dir.mktmpdir("symlink-", BASELINE_ROOT.to_s) do |directory|
      root = Pathname.new(directory)
      path = root.join("baseline.yaml")
      image = root.join("page-001.png")
      image.make_symlink("/etc/hosts")
      record = BaselineRecord.new(path, draft_data, capture: true)
      error = assert_raises(Error) { record.image_path(record.images.first) }
      assert_includes error.message, "escapes its record directory"
    end
  end

  def test_promotion_rejects_symbolic_linked_candidate_root
    Dir.mktmpdir("promote-", BASELINE_ROOT.to_s) do |directory|
      record_directory = Pathname.new(directory).join("article")
      FileUtils.mkdir_p(record_directory)
      record_path = record_directory.join("baseline.yaml")
      record_path.write(YAML.dump(draft_data))
      record = BaselineRecord.load(record_path, capture: true)
      service = Service.new
      candidate = service.candidate_directory(record)
      FileUtils.mkdir_p(candidate.dirname)
      Dir.mktmpdir do |outside|
        FileUtils.rm_rf(candidate)
        FileUtils.ln_s(outside, candidate)
        error = assert_raises(Error) { service.promote(record_path) }
        assert_includes error.message, "candidate directory cannot be a symbolic link"
      ensure
        FileUtils.rm_f(candidate)
      end
    end
  end

  def test_cli_returns_failure_for_pixel_mismatch
    service = Object.new
    service.define_singleton_method(:check) { |_path| raise MismatchError, "page 1: 1 unequal pixels" }
    output = StringIO.new
    errors = StringIO.new
    status = CLI.new(service: service, out: output, err: errors).run(["check", "record.yaml"])
    assert_equal 1, status
    assert_includes errors.string, "page 1: 1 unequal pixels"
  end

  def test_comparator_rejects_stale_baseline_hash
    Dir.mktmpdir do |directory|
      image = Pathname.new(directory).join("baseline.png")
      image.write("not an image")
      error = assert_raises(Error) { Comparator.new.verify_hash!(image, "0" * 64) }
      assert_includes error.message, "stale baseline hash"
    end
  end

  def test_builder_rejects_missing_fresh_outputs
    Dir.mktmpdir do |directory|
      root = Pathname.new(directory)
      error = assert_raises(Error) do
        Builder.new.assert_fresh_outputs!(root.join("missing.pdf"), root.join("missing.fls"))
      end
      assert_includes error.message, "fresh PDF"
    end
  end

  def test_rasterizer_rejects_out_of_range_page
    error = assert_raises(Error) { Rasterizer.new.validate_pages!([2], 1) }
    assert_includes error.message, "outside 1..1"
  end

  def test_comparator_reports_planted_pixel_mismatch
    Dir.mktmpdir do |directory|
      root = Pathname.new(directory)
      baseline = root.join("baseline.png")
      candidate = root.join("candidate.png")
      diff = root.join("diff.png")
      runner = CommandRunner.new
      runner.run!("magick", "-size", "2x2", "xc:white", "PNG32:#{baseline}")
      runner.run!("magick", "-size", "2x2", "xc:white", "-fill", "black", "-draw", "point 0,0", "PNG32:#{candidate}")
      unequal = Comparator.new(runner).compare(baseline, candidate, diff)
      assert_equal 1, unequal
      assert_predicate diff, :file?
    end
  end
end
