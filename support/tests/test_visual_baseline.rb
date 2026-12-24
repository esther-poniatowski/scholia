# frozen_string_literal: true

require "minitest/autorun"
require "pathname"
require "stringio"
require "tmpdir"

require_relative "../visual_baseline"

class VisualBaselineTest < Minitest::Test
  include ScholiaVisualBaseline

  # The records of the tests lie among the records of one package.
  BASELINES = ROOT.join("scholia-classic/tests/visual-baselines")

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
    BASELINES.join(name, "article", "baseline.yaml")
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

  def test_task_list_reader_ignores_the_locale_encoding
    previous = Encoding.default_external
    Dir.mktmpdir do |directory|
      tasks = Pathname.new(directory).join("TODO.md")
      tasks.write("- [x] **done-task:** Done. \u2705 2026-12-07\n- [ ] **slice-plain:** Build it.\n", encoding: "UTF-8")
      Encoding.default_external = Encoding::US_ASCII
      assert_equal ["slice-plain"], TaskList.open_task_ids(tasks)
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

  def test_external_input_digest_ignores_repository_source
    Dir.mktmpdir do |directory|
      root = Pathname.new(directory)
      external = root.join("external.sty")
      external.write("external dependency")
      first = root.join("first.fls")
      second = root.join("second.fls")
      first.write("INPUT #{ROOT.join('scholia/src/scholia.sty')}\nINPUT #{external}\n")
      second.write("INPUT #{ROOT.join('paideia/src/paideia.sty')}\nINPUT #{external}\n")
      runner = Object.new
      runner.define_singleton_method(:run!) { |*_args| ["#{root}\n", ""] }
      builder = Builder.new(runner)
      first_digest = builder.send(:tex_inputs_digest, first, root.join("build"))
      second_digest = builder.send(:tex_inputs_digest, second, root.join("build"))
      assert_equal first_digest, second_digest
    end
  end

  def test_baseline_image_rejects_symbolic_link
    Dir.mktmpdir("symlink-", BASELINES.to_s) do |directory|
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
    Dir.mktmpdir("promote-", BASELINES.to_s) do |directory|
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

  def test_record_lies_below_the_baselines_of_a_package
    record = BaselineRecord.new(record_path, draft_data, capture: true)
    assert_equal ROOT.join("scholia-classic"), record.package_root
    outside = ROOT.join("tests/visual-baselines/test/article/baseline.yaml")
    error = assert_raises(Error) { BaselineRecord.new(outside, draft_data, capture: true) }
    assert_includes error.message, "below <package>/tests/visual-baselines"
  end

  # A runner that records each latexmk call and writes the outputs that the call names.
  def recording_runner(root, calls)
    runner = Object.new
    runner.define_singleton_method(:run!) do |*command, env: {}, chdir: ROOT|
      if command.first == "latexmk"
        calls << { command: command, env: env }
        outdir = Pathname.new(command.find { |item| item.start_with?("-outdir=") }.delete_prefix("-outdir="))
        stem = File.basename(command.last, ".tex")
        outdir.join("#{stem}.pdf").write("%PDF")
        outdir.join("#{stem}.fls").write("INPUT #{command.last}\n")
      end
      ["#{root}\n", ""]
    end
    runner
  end

  def test_builder_reads_the_given_tree_or_the_package_sources
    Dir.mktmpdir do |directory|
      record = BaselineRecord.new(record_path, draft_data, capture: true)
      calls = []
      Builder.new(recording_runner(directory, calls), tree: directory).build(record)
      Builder.new(recording_runner(directory, calls)).build(record)
      assert_equal "#{Pathname.new(directory).expand_path}:", calls.first[:env].fetch("TEXINPUTS")
      assert_equal SOURCE_TREE, calls.last[:env].fetch("TEXINPUTS")
      PACKAGES.each { |package| assert_includes SOURCE_TREE, "#{ROOT.join(package, 'src')}//" }
      assert_equal ROOT.join("scholia-classic/tests/test-cards.tex").to_s, calls.first[:command].last
    end
  end

  def test_check_of_a_package_compares_its_records_without_the_audit
    service = Service.new(package: "semeia")
    checked = []
    service.define_singleton_method(:audit!) { raise Error, "audit ran" }
    service.define_singleton_method(:check) { |path| checked << path; [] }
    service.check_all
    refute_empty checked
    assert(checked.all? { |path| path.to_s.start_with?(ROOT.join("semeia/tests/visual-baselines").to_s) })
    assert_raises(Error) { Service.new(package: "other") }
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

  # Stand-ins for the build, toolchain, rasterizer and comparator of a
  # promotion; `unequal` is the pixel count that the fresh rendering differs by.
  def promotion_service(unequal)
    toolchain_ids = {
      "ruby" => "ruby", "psych" => "psych", "latexmk" => "latexmk", "engine" => "pdflatex",
      "texlive" => "texlive", "page-inspector" => "pdfinfo", "rasterizer" => "pdftoppm",
      "comparator" => "magick", "external-tex-inputs-sha256" => "0" * 64
    }
    builder = Object.new
    builder.define_singleton_method(:build) { |_record| BuildResult.new(pdf: "fixture.pdf", tex_inputs_sha256: "0" * 64) }
    toolchain = Toolchain.new
    toolchain.define_singleton_method(:identities) { |_digest| toolchain_ids }
    rasterizer = Object.new
    rasterizer.define_singleton_method(:page_count) { |_pdf| 1 }
    rasterizer.define_singleton_method(:validate_pages!) { |_pages, _count| nil }
    rasterizer.define_singleton_method(:render) { |_pdf, _page, _dpi, output| output.write("fresh") }
    comparator = Object.new
    comparator.define_singleton_method(:verify_hash!) { |_image, _sha| nil }
    comparator.define_singleton_method(:compare) { |_baseline, _candidate, _diff| unequal }
    [Service.new(builder: builder, toolchain: toolchain, rasterizer: rasterizer, comparator: comparator), toolchain_ids]
  end

  def with_promotion_candidate(unequal)
    Dir.mktmpdir("promote-", BASELINES.to_s) do |directory|
      record_path = Pathname.new(directory).join("article", "baseline.yaml")
      FileUtils.mkdir_p(record_path.dirname)
      record_path.write(YAML.dump(draft_data))
      service, toolchain_ids = promotion_service(unequal)
      candidate = service.candidate_directory(BaselineRecord.load(record_path, capture: true))
      FileUtils.rm_rf(candidate)
      FileUtils.mkdir_p(candidate)
      candidate.join("page-001.png").write("captured")
      images = [draft_data.fetch("images").first.merge("sha256" => "0" * 64)]
      candidate.join("baseline.yaml").write(YAML.dump(draft_data.merge("toolchain" => toolchain_ids, "images" => images)))
      yield service, record_path
    ensure
      FileUtils.rm_rf(candidate) if candidate
    end
  end

  def test_promotion_rejects_stale_candidate
    with_promotion_candidate(7) do |service, record_path|
      before = record_path.read
      error = assert_raises(Error) { service.promote(record_path) }
      assert_includes error.message, "candidate is stale"
      assert_includes error.message, "page 1: 7 unequal pixels"
      assert_equal before, record_path.read
    end
  end

  def test_promotion_accepts_fresh_candidate
    with_promotion_candidate(0) do |service, record_path|
      service.promote(record_path)
      assert_includes record_path.read, "external-tex-inputs-sha256"
      assert_equal "captured", record_path.dirname.join("page-001.png").read
    end
  end
end
