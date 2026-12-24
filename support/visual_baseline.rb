# frozen_string_literal: true

require "digest"
require "fileutils"
require "open3"
require "pathname"
require "psych"
require "securerandom"
require "yaml"

require_relative "scholia_records"

module ScholiaVisualBaseline
  Error = ScholiaRecords::Error
  class MismatchError < Error; end

  YamlFile = ScholiaRecords::YamlFile
  ROOT = ScholiaRecords::ROOT
  TEXT_ENCODING = ScholiaRecords::TEXT_ENCODING
  TARGET_ID = ScholiaRecords::TARGET_ID
  PACKAGES = %w[semeia scholia paideia scholia-classic].freeze
  COVERAGE_PATH = ROOT.join("tests/visual-baselines/coverage.yaml")
  # Without a tree, a build reads the sources of the four packages, never a copy in build/.
  SOURCE_TREE = PACKAGES.map { |package| "#{ROOT}/#{package}/src//" }.join(":") + ":"
  TASK_LIST_PATH = ROOT.join("TODO.md")
  BUILD_ROOT = ROOT.join("build/visual-baselines")
  SHA256 = /\A[0-9a-f]{64}\z/
  ALLOWED_GATES = %w[visual behavior delivery compatibility locale-parity].freeze

  module Validation
    module_function

    def mapping(value, context)
      raise Error, "#{context} must be a mapping" unless value.is_a?(Hash)

      value
    end

    def sequence(value, context)
      raise Error, "#{context} must be a sequence" unless value.is_a?(Array)

      value
    end

    def exact_keys(mapping, allowed, context, required: allowed)
      unknown = mapping.keys - allowed
      missing = required - mapping.keys
      raise Error, "#{context} has unknown key(s): #{unknown.join(', ')}" unless unknown.empty?
      raise Error, "#{context} lacks key(s): #{missing.join(', ')}" unless missing.empty?
    end

    def nonempty_string(value, context)
      raise Error, "#{context} must be a nonempty string" unless value.is_a?(String) && !value.strip.empty?

      value
    end

    def target_id(value, context)
      value = nonempty_string(value, context)
      raise Error, "#{context} is not a stable target identifier: #{value}" unless TARGET_ID.match?(value)

      value
    end

    def relative_path(value, context, root:, suffix: nil)
      value = nonempty_string(value, context)
      path = Pathname.new(value)
      raise Error, "#{context} must be repository-relative" if path.absolute?
      raise Error, "#{context} cannot contain parent traversal" if path.each_filename.include?("..")
      raise Error, "#{context} must end in #{suffix}" if suffix && path.extname != suffix

      expanded = root.join(path).cleanpath
      prefix = root.to_s + File::SEPARATOR
      raise Error, "#{context} escapes its declared root" unless expanded.to_s.start_with?(prefix)

      path.cleanpath.to_s
    end
  end

  class CoverageRegistry
    attr_reader :targets

    def self.load(path = COVERAGE_PATH)
      data = YamlFile.load(path)
      Validation.exact_keys(data, %w[schema targets], path.to_s)
      raise Error, "#{path} uses unsupported schema #{data['schema'].inspect}" unless data["schema"] == 1

      seen = {}
      targets = Validation.sequence(data["targets"], "#{path} targets").map.with_index do |raw, index|
        context = "#{path} target #{index + 1}"
        item = Validation.mapping(raw, context)
        gate = item["gate"]
        if gate == "visual"
          Validation.exact_keys(item, %w[id gate pending], context, required: %w[id gate])
        else
          Validation.exact_keys(item, %w[id gate evidence reason], context)
        end
        id = Validation.target_id(item["id"], "#{context} id")
        raise Error, "#{path} repeats target #{id}" if seen[id]
        raise Error, "#{context} has unsupported gate #{gate.inspect}" unless ALLOWED_GATES.include?(gate)
        if gate != "visual"
          Validation.nonempty_string(item["evidence"], "#{context} evidence")
          Validation.nonempty_string(item["reason"], "#{context} reason")
        end
        Validation.target_id(item["pending"], "#{context} pending task") if item.key?("pending")

        seen[id] = true
        item
      end
      new(targets)
    end

    def initialize(targets)
      @targets = targets
      @by_id = targets.to_h { |target| [target.fetch("id"), target] }
    end

    def ids
      @by_id.keys
    end

    def visual_ids
      targets.select { |target| target.fetch("gate") == "visual" }.map { |target| target.fetch("id") }
    end

    # Maps each visual target that no current source draws to the task that creates it.
    def pending_tasks
      targets.select { |target| target.key?("pending") }.to_h { |target| [target.fetch("id"), target.fetch("pending")] }
    end

    def visual?(id)
      @by_id.fetch(id).fetch("gate") == "visual"
    rescue KeyError
      raise Error, "baseline names unregistered target #{id}"
    end
  end

  class TaskList
    TASK_LINE = /\A- \[([ x])\] \*\*([a-z0-9-]+):\*\*/

    def self.open_task_ids(path = TASK_LIST_PATH)
      parse(path.each_line(encoding: TEXT_ENCODING))
    end

    # Reads the identifier of each top-level task and keeps the open ones.
    def self.parse(lines)
      lines.map { |line| line.match(TASK_LINE) }.compact.select { |match| match[1] == " " }.map { |match| match[2] }
    end
  end

  AuditResult = Struct.new(:record_count, :pending_tasks)

  # Decides whether every target has a gate and every visual target has images or an open task.
  class CoverageAudit
    def initialize(registry:, target_ids:, covered_ids:, open_task_ids:)
      @registry = registry
      @target_ids = target_ids
      @covered_ids = covered_ids
      @open_task_ids = open_task_ids
    end

    def verify!
      missing = @target_ids - @registry.ids
      extra = @registry.ids - @target_ids
      raise Error, "coverage registry lacks target(s) of the package records: #{missing.join(', ')}" unless missing.empty?
      raise Error, "coverage registry has unknown target(s): #{extra.join(', ')}" unless extra.empty?

      pending = @registry.pending_tasks
      drawn = pending.keys & @covered_ids
      raise Error, "pending target(s) have committed images; remove their pending task: #{drawn.join(', ')}" unless drawn.empty?

      closed = pending.reject { |_id, task| @open_task_ids.include?(task) }
      unless closed.empty?
        listed = closed.map { |id, task| "#{id} (#{task})" }.join(", ")
        raise Error, "pending target(s) name a task that the task list does not hold open: #{listed}"
      end

      missing_visual = @registry.visual_ids - @covered_ids - pending.keys
      raise Error, "visual target(s) lack committed images: #{missing_visual.join(', ')}" unless missing_visual.empty?

      pending
    end
  end

  class BaselineRecord
    ROOT_KEYS = %w[schema fixture dpi toolchain images].freeze
    TOOLCHAIN_KEYS = %w[ruby psych latexmk engine texlive page-inspector rasterizer comparator external-tex-inputs-sha256].freeze
    IMAGE_KEYS = %w[page path sha256 target-units].freeze

    attr_reader :path, :fixture, :dpi, :toolchain, :images

    def self.load(path, capture: false)
      new(Pathname.new(path).realpath, YamlFile.load(Pathname.new(path)), capture: capture)
    rescue Errno::ENOENT
      raise Error, "baseline record does not exist: #{path}"
    end

    def initialize(path, data, capture: false)
      @path = path
      validate_location!
      required = capture ? %w[schema fixture dpi images] : ROOT_KEYS
      Validation.exact_keys(data, ROOT_KEYS, path.to_s, required: required)
      raise Error, "#{path} uses unsupported schema #{data['schema'].inspect}" unless data["schema"] == 1

      @fixture = Validation.relative_path(data["fixture"], "#{path} fixture", root: package_root, suffix: ".tex")
      raise Error, "#{path} fixture must stay below tests/" unless @fixture.start_with?("tests/")
      fixture_path = package_root.join(@fixture)
      raise Error, "#{path} fixture does not exist: #{@fixture}" unless fixture_path.file?
      tests_root = package_root.join("tests").realpath
      unless fixture_path.realpath.to_s.start_with?(tests_root.to_s + File::SEPARATOR)
        raise Error, "#{path} fixture resolves outside tests/: #{@fixture}"
      end
      raise Error, "#{path} fixture cannot be a symbolic link: #{@fixture}" if fixture_path.symlink?
      @dpi = data["dpi"]
      raise Error, "#{path} dpi must equal 144" unless @dpi == 144
      @toolchain = validate_toolchain(data["toolchain"], capture)
      @images = validate_images(data["images"], capture)
    end

    def complete?
      toolchain && images.all? { |image| image["sha256"] }
    end

    # The package folder that holds the record; its fixture path is relative to it.
    def package_root
      ROOT.join(@package)
    end

    def relative_path
      path.relative_path_from(ROOT).to_s
    end

    def key
      Digest::SHA256.hexdigest(relative_path)[0, 16]
    end

    def pages
      images.map { |image| image.fetch("page") }
    end

    def target_ids
      images.flat_map { |image| image.fetch("target-units") }.uniq
    end

    def image_path(image)
      image_path = path.dirname.join(image.fetch("path"))
      return image_path unless image_path.exist?

      resolved = image_path.realpath
      prefix = path.dirname.realpath.to_s + File::SEPARATOR
      raise Error, "baseline image escapes its record directory: #{image_path}" unless resolved.to_s.start_with?(prefix)
      raise Error, "baseline images cannot be symbolic links: #{image_path}" if image_path.symlink?

      resolved
    end

    def to_h(toolchain:, images:)
      {
        "schema" => 1,
        "fixture" => fixture,
        "dpi" => dpi,
        "toolchain" => toolchain,
        "images" => images
      }
    end

    private

    def validate_location!
      @package = PACKAGES.find { |package| path.to_s.start_with?(ROOT.join(package, "tests/visual-baselines").to_s + File::SEPARATOR) }
      raise Error, "baseline record must stay below <package>/tests/visual-baselines: #{path}" unless @package
      raise Error, "baseline record must be named baseline.yaml" unless path.basename.to_s == "baseline.yaml"
    end

    def validate_toolchain(raw, capture)
      return nil if capture && raw.nil?

      item = Validation.mapping(raw, "#{path} toolchain")
      Validation.exact_keys(item, TOOLCHAIN_KEYS, "#{path} toolchain")
      TOOLCHAIN_KEYS.each { |key| Validation.nonempty_string(item[key], "#{path} toolchain #{key}") }
      digest = item["external-tex-inputs-sha256"]
      raise Error, "#{path} has invalid external TeX-input digest" unless SHA256.match?(digest)
      item
    end

    def validate_images(raw, capture)
      seen_pages = {}
      seen_paths = {}
      items = Validation.sequence(raw, "#{path} images")
      raise Error, "#{path} images cannot be empty" if items.empty?

      items.map.with_index do |raw_image, index|
        context = "#{path} image #{index + 1}"
        item = Validation.mapping(raw_image, context)
        required = capture ? %w[page path target-units] : IMAGE_KEYS
        Validation.exact_keys(item, IMAGE_KEYS, context, required: required)
        page = item["page"]
        raise Error, "#{context} page must be a positive integer" unless page.is_a?(Integer) && page.positive?
        raise Error, "#{path} repeats selected page #{page}" if seen_pages[page]
        seen_pages[page] = true

        image_path = Validation.relative_path(item["path"], "#{context} path", root: path.dirname, suffix: ".png")
        raise Error, "#{context} path must name a file beside the record" if image_path.include?(File::SEPARATOR)
        raise Error, "#{path} repeats image path #{image_path}" if seen_paths[image_path]
        seen_paths[image_path] = true

        sha = item["sha256"]
        if sha
          raise Error, "#{context} has invalid SHA-256" unless sha.is_a?(String) && SHA256.match?(sha)
        elsif !capture
          raise Error, "#{context} lacks SHA-256"
        end

        targets = Validation.sequence(item["target-units"], "#{context} target-units")
        raise Error, "#{context} target-units cannot be empty" if targets.empty?
        target_ids = targets.map.with_index do |target, target_index|
          Validation.target_id(target, "#{context} target-units #{target_index + 1}")
        end
        raise Error, "#{context} repeats a target identifier" unless target_ids.uniq.length == target_ids.length

        {
          "page" => page,
          "path" => image_path,
          "sha256" => sha,
          "target-units" => target_ids
        }
      end
    end
  end

  class CommandRunner
    def run!(*command, env: {}, chdir: ROOT)
      stdout, stderr, status = Open3.capture3(env, *command, chdir: chdir.to_s)
      return [stdout, stderr] if status.success?

      detail = [stdout, stderr].reject(&:empty?).join("\n")
      raise Error, "command failed (#{command.join(' ')}):\n#{detail}"
    rescue Errno::ENOENT
      raise Error, "required command is unavailable: #{command.first}"
    end

    def run(*command, env: {}, chdir: ROOT)
      Open3.capture3(env, *command, chdir: chdir.to_s)
    rescue Errno::ENOENT
      raise Error, "required command is unavailable: #{command.first}"
    end
  end

  class Toolchain
    def initialize(runner = CommandRunner.new)
      @runner = runner
    end

    def identities(tex_inputs_sha256)
      {
        "ruby" => RUBY_DESCRIPTION,
        "psych" => "psych #{Psych::VERSION}",
        "latexmk" => matching_line(%w[latexmk -v], /Version/),
        "engine" => first_line(%w[pdflatex --version]),
        "texlive" => first_line(%w[tlmgr version]),
        "page-inspector" => first_line(%w[pdfinfo -v], stderr: true).sub(/\Apdfinfo version\s*/i, "pdfinfo "),
        "rasterizer" => first_line(%w[pdftoppm -v], stderr: true).sub(/\Apdftoppm version\s*/i, "pdftoppm "),
        "comparator" => first_line(%w[magick -version]).sub(/\AVersion:\s*ImageMagick\s*/i, "imagemagick "),
        "external-tex-inputs-sha256" => tex_inputs_sha256
      }
    end

    def verify!(expected, actual)
      expected.each do |key, value|
        next if actual[key] == value

        raise Error, "toolchain mismatch for #{key}: expected #{value.inspect}, found #{actual[key].inspect}"
      end
    end

    private

    def first_line(command, stderr: false)
      stdout, error = @runner.run!(*command)
      text = stderr ? error : stdout
      Validation.nonempty_string(text.lines.first&.strip, command.join(" "))
    end

    def matching_line(command, pattern)
      stdout, stderr = @runner.run!(*command)
      line = (stdout + stderr).lines.find { |candidate| pattern.match?(candidate) }
      Validation.nonempty_string(line&.strip, command.join(" "))
    end
  end

  BuildResult = Struct.new(:directory, :pdf, :recorder, :tex_inputs_sha256, keyword_init: true)

  class Builder
    SOURCE_DATE_EPOCH = "946684800"

    def initialize(runner = CommandRunner.new, tree: nil)
      @runner = runner
      @tex_inputs = tree ? "#{Pathname.new(tree).expand_path}:" : SOURCE_TREE
    end

    def build(record)
      directory = BUILD_ROOT.join("work", record.key)
      FileUtils.rm_rf(directory)
      FileUtils.mkdir_p(directory)
      fixture = record.package_root.join(record.fixture)
      stem = fixture.basename(".tex").to_s
      env = {
        "TEXINPUTS" => @tex_inputs,
        "SOURCE_DATE_EPOCH" => SOURCE_DATE_EPOCH,
        "FORCE_SOURCE_DATE" => "1"
      }
      @runner.run!(
        "latexmk", "-pdf", "-interaction=nonstopmode", "-halt-on-error",
        "-file-line-error", "-recorder", "-outdir=#{directory}", fixture.to_s,
        env: env
      )
      pdf = directory.join("#{stem}.pdf")
      recorder = directory.join("#{stem}.fls")
      assert_fresh_outputs!(pdf, recorder)
      BuildResult.new(
        directory: directory,
        pdf: pdf,
        recorder: recorder,
        tex_inputs_sha256: tex_inputs_digest(recorder, directory)
      )
    end

    def assert_fresh_outputs!(pdf, recorder)
      raise Error, "builder did not write a fresh PDF: #{pdf}" unless pdf.file? && pdf.size.positive?
      raise Error, "builder did not write a fresh recorder: #{recorder}" unless recorder.file? && recorder.size.positive?
    end

    private

    def tex_inputs_digest(recorder, build_directory)
      texmf_root = Pathname.new(@runner.run!("kpsewhich", "--var-value=TEXMFROOT").first.strip).realpath
      entries = []
      recorder.each_line(encoding: TEXT_ENCODING) do |line|
        next unless line.start_with?("INPUT ")

        raw = line.delete_prefix("INPUT ").strip
        input = Pathname.new(raw)
        input = ROOT.join(input) unless input.absolute?
        next unless input.file?

        input = input.realpath
        next if within?(input, build_directory) || within?(input, ROOT)

        logical = if within?(input, texmf_root)
                    "texlive/#{input.relative_path_from(texmf_root)}"
                  else
                    "external/#{input.basename}"
                  end
        entries << "#{logical}\0#{Digest::SHA256.file(input).hexdigest}"
      end
      Digest::SHA256.hexdigest(entries.uniq.sort.join("\n"))
    end

    def within?(path, root)
      path == root || path.to_s.start_with?(root.to_s + File::SEPARATOR)
    end
  end

  class Rasterizer
    def initialize(runner = CommandRunner.new)
      @runner = runner
    end

    def page_count(pdf)
      stdout, = @runner.run!("pdfinfo", pdf.to_s)
      match = stdout.match(/^Pages:\s+(\d+)$/)
      raise Error, "pdfinfo did not report a page count for #{pdf}" unless match

      match[1].to_i
    end

    def validate_pages!(pages, count)
      raise Error, "selected pages contain duplicates" unless pages.uniq.length == pages.length
      invalid = pages.reject { |page| page.between?(1, count) }
      raise Error, "selected page(s) outside 1..#{count}: #{invalid.join(', ')}" unless invalid.empty?
    end

    def render(pdf, page, dpi, output)
      raw_prefix = output.dirname.join("raw-#{page}")
      raw = Pathname.new("#{raw_prefix}.png")
      @runner.run!(
        "pdftoppm", "-f", page.to_s, "-l", page.to_s, "-singlefile",
        "-png", "-r", dpi.to_s, pdf.to_s, raw_prefix.to_s
      )
      raise Error, "rasterizer did not write page #{page}" unless raw.file? && raw.size.positive?

      @runner.run!(
        "magick", raw.to_s, "-alpha", "on", "-colorspace", "sRGB",
        "-depth", "8", "-strip", "-define", "png:exclude-chunks=date,time",
        "PNG32:#{output}"
      )
      FileUtils.rm_f(raw)
      raise Error, "normalizer did not write page #{page}" unless output.file? && output.size.positive?
    end
  end

  class Comparator
    def initialize(runner = CommandRunner.new)
      @runner = runner
    end

    def verify_hash!(image, expected)
      actual = Digest::SHA256.file(image).hexdigest
      raise Error, "stale baseline hash for #{image}: expected #{expected}, found #{actual}" unless actual == expected

      actual
    end

    def compare(baseline, candidate, diff)
      baseline_shape = identify(baseline)
      candidate_shape = identify(candidate)
      unless baseline_shape == candidate_shape
        raise Error, "image shape differs: baseline #{baseline_shape}, candidate #{candidate_shape}"
      end

      _stdout, stderr, status = @runner.run(
        "magick", "compare", "-metric", "AE", baseline.to_s, candidate.to_s, diff.to_s
      )
      metric = stderr.strip
      metric_match = metric.match(/\A(\d+(?:\.\d+)?)/)
      raise Error, "ImageMagick did not report an absolute-error metric" unless metric_match
      absolute_error = metric_match[1].to_f
      raise Error, "ImageMagick comparison failed for #{baseline}" unless [0, 1].include?(status.exitstatus)

      count, = @runner.run!(
        "magick", baseline.to_s, candidate.to_s, "-compose", "difference", "-composite",
        "-separate", "-evaluate-sequence", "max", "-threshold", "0",
        "-format", "%[fx:mean*w*h]", "info:"
      )
      raise Error, "ImageMagick did not report an unequal-pixel count" unless /\A\d+(?:\.0+)?\z/.match?(count.strip)
      unequal = count.to_f.to_i
      if absolute_error.zero? != unequal.zero?
        raise Error, "ImageMagick AE metric disagrees with the decoded unequal-pixel count (#{metric})"
      end
      if (status.exitstatus.zero? && !unequal.zero?) || (status.exitstatus == 1 && unequal.zero?)
        raise Error, "ImageMagick AE status disagrees with the decoded unequal-pixel count (#{metric})"
      end
      FileUtils.rm_f(diff) if unequal.zero?
      unequal
    end

    private

    def identify(image)
      stdout, = @runner.run!("magick", "identify", "-format", "%wx%h %[channels]", image.to_s)
      Validation.nonempty_string(stdout.strip, "image shape for #{image}")
    end
  end

  class Service
    def initialize(
      registry: CoverageRegistry.load,
      runner: CommandRunner.new,
      builder: nil,
      rasterizer: nil,
      comparator: nil,
      toolchain: nil,
      package: nil,
      tree: nil
    )
      raise Error, "unknown package #{package}" if package && !PACKAGES.include?(package)

      @registry = registry
      @runner = runner
      @package = package
      @builder = builder || Builder.new(runner, tree: tree)
      @rasterizer = rasterizer || Rasterizer.new(runner)
      @comparator = comparator || Comparator.new(runner)
      @toolchain = toolchain || Toolchain.new(runner)
    end

    def audit!
      records = record_paths.map { |path| BaselineRecord.load(path) }
      records.each { |record| validate_record_targets!(record) }
      pending = CoverageAudit.new(
        registry: @registry,
        target_ids: ScholiaRecords::TargetUnits.join(
          PACKAGES.map { |package| ScholiaRecords::TargetUnits.load(ROOT.join(package)) }
        ).targets.map(&:id),
        covered_ids: records.flat_map(&:target_ids).uniq,
        open_task_ids: TaskList.open_task_ids
      ).verify!
      AuditResult.new(records.length, pending)
    end

    def capture(record_path)
      record = BaselineRecord.load(record_path, capture: true)
      validate_record_targets!(record)
      build = @builder.build(record)
      page_count = @rasterizer.page_count(build.pdf)
      @rasterizer.validate_pages!(record.pages, page_count)
      candidate = candidate_directory(record)
      staging = candidate.dirname.join(".#{candidate.basename}.capture-#{SecureRandom.hex(6)}")
      FileUtils.rm_rf(staging)
      FileUtils.mkdir_p(staging)

      images = record.images.map do |image|
        output = staging.join(image.fetch("path"))
        @rasterizer.render(build.pdf, image.fetch("page"), record.dpi, output)
        image.merge("sha256" => Digest::SHA256.file(output).hexdigest)
      end
      identities = @toolchain.identities(build.tex_inputs_sha256)
      staging.join("baseline.yaml").write(YAML.dump(record.to_h(toolchain: identities, images: images)))
      FileUtils.rm_rf(candidate)
      FileUtils.mv(staging, candidate)
      candidate
    rescue StandardError
      FileUtils.rm_rf(staging) if defined?(staging) && staging && staging.exist?
      raise
    end

    def promote(record_path)
      record = BaselineRecord.load(record_path, capture: true)
      candidate = candidate_directory(record)
      raise Error, "candidate directory does not exist: #{candidate}" unless candidate.directory?
      raise Error, "candidate directory cannot be a symbolic link: #{candidate}" if candidate.symlink?
      capture_root = BUILD_ROOT.join("captures").realpath
      unless candidate.realpath.to_s.start_with?(capture_root.to_s + File::SEPARATOR)
        raise Error, "candidate directory escapes the capture root: #{candidate}"
      end
      candidate_record_path = candidate.join("baseline.yaml")
      if candidate_record_path.symlink?
        raise Error, "candidate record cannot be a symbolic link: #{candidate_record_path}"
      end
      candidate_record = BaselineRecord.new(record.path, YamlFile.load(candidate_record_path))
      validate_record_targets!(candidate_record)
      declaration = lambda do |item|
        item.images.map { |image| image.values_at("page", "path", "target-units") }
      end
      unless [record.fixture, record.dpi, declaration.call(record)] ==
             [candidate_record.fixture, candidate_record.dpi, declaration.call(candidate_record)]
        raise Error, "candidate no longer matches the declared fixture or image assignments"
      end
      candidate_record.images.each do |image|
        candidate_image = candidate.join(image.fetch("path"))
        raise Error, "candidate image cannot be a symbolic link: #{candidate_image}" if candidate_image.symlink?
        prefix = candidate.realpath.to_s + File::SEPARATOR
        unless candidate_image.realpath.to_s.start_with?(prefix)
          raise Error, "candidate image escapes its capture directory: #{candidate_image}"
        end
        @comparator.verify_hash!(candidate_image, image.fetch("sha256"))
      end
      verify_fresh_candidate!(candidate_record, candidate)

      destination = record.path.dirname
      staging = destination.dirname.join(".#{destination.basename}.promote-#{SecureRandom.hex(6)}")
      backup = destination.dirname.join(".#{destination.basename}.backup-#{SecureRandom.hex(6)}")
      FileUtils.cp_r(candidate, staging)
      FileUtils.mv(destination, backup)
      FileUtils.mv(staging, destination)
      FileUtils.rm_rf(backup)
      destination
    rescue StandardError
      FileUtils.mv(backup, destination) if backup && backup.exist? && !destination.exist?
      FileUtils.rm_rf(staging) if staging && staging.exist?
      raise
    end

    def check(record_path)
      record = BaselineRecord.load(record_path)
      validate_record_targets!(record)
      record.images.each do |image|
        @comparator.verify_hash!(record.image_path(image), image.fetch("sha256"))
      end
      build = @builder.build(record)
      @toolchain.verify!(record.toolchain, @toolchain.identities(build.tex_inputs_sha256))
      page_count = @rasterizer.page_count(build.pdf)
      @rasterizer.validate_pages!(record.pages, page_count)
      output = BUILD_ROOT.join("checks", record.key)
      FileUtils.rm_rf(output)
      FileUtils.mkdir_p(output)

      results = record.images.map do |image|
        candidate = output.join(image.fetch("path"))
        diff = output.join("diff-#{image.fetch('path')}")
        @rasterizer.render(build.pdf, image.fetch("page"), record.dpi, candidate)
        unequal = @comparator.compare(record.image_path(image), candidate, diff)
        {
          page: image.fetch("page"),
          baseline_sha256: image.fetch("sha256"),
          candidate_sha256: Digest::SHA256.file(candidate).hexdigest,
          unequal_pixels: unequal,
          diff: unequal.zero? ? nil : diff
        }
      end
      mismatches = results.reject { |result| result.fetch(:unequal_pixels).zero? }
      unless mismatches.empty?
        details = mismatches.map do |result|
          "page #{result.fetch(:page)}: #{result.fetch(:unequal_pixels)} unequal pixels; diff #{result.fetch(:diff)}"
        end
        raise MismatchError, details.join("\n")
      end
      results
    end

    # The coverage audit reads the records of the four packages, so a check of
    # one package compares the pages of its records only; the build file of the
    # repository runs the audit.
    def check_all
      audit! unless @package
      record_paths.to_h { |path| [path, check(path)] }
    end

    def candidate_directory(record)
      BUILD_ROOT.join("captures", record.key)
    end

    private

    # A candidate is fresh when a build of the current sources renders the
    # same images with the same toolchain. The recorded digest covers only the
    # external TeX inputs, so a candidate captured before a repository source
    # changed passes every recorded check; only a new rendering exposes it.
    def verify_fresh_candidate!(candidate_record, candidate)
      build = @builder.build(candidate_record)
      @toolchain.verify!(candidate_record.toolchain, @toolchain.identities(build.tex_inputs_sha256))
      @rasterizer.validate_pages!(candidate_record.pages, @rasterizer.page_count(build.pdf))
      output = BUILD_ROOT.join("promotions", candidate_record.key)
      FileUtils.rm_rf(output)
      FileUtils.mkdir_p(output)
      stale = candidate_record.images.map do |image|
        fresh = output.join(image.fetch("path"))
        diff = output.join("diff-#{image.fetch('path')}")
        @rasterizer.render(build.pdf, image.fetch("page"), candidate_record.dpi, fresh)
        unequal = @comparator.compare(candidate.join(image.fetch("path")), fresh, diff)
        "page #{image.fetch('page')}: #{unequal} unequal pixels; diff #{diff}" unless unequal.zero?
      end.compact
      return if stale.empty?

      raise Error, "candidate is stale against the current sources; capture it again\n#{stale.join("\n")}"
    end

    def validate_record_targets!(record)
      record.target_ids.each do |id|
        raise Error, "#{record.path} assigns nonvisual target #{id} to an image" unless @registry.visual?(id)
      end
    end

    def record_paths
      (@package ? [@package] : PACKAGES).flat_map { |package| ROOT.join(package, "tests/visual-baselines").glob("**/baseline.yaml") }.sort
    end
  end

  class CLI
    def initialize(service: nil, out: $stdout, err: $stderr)
      @service = service
      @out = out
      @err = err
    end

    def run(arguments)
      args = arguments.dup
      command = args.shift
      options = {}
      while %w[--package --tree].include?(args.first)
        option = args.shift
        return usage if args.empty?

        options[option.delete_prefix("--").to_sym] = args.shift
      end
      return usage unless options.empty? || command == "check"

      @service ||= Service.new(**options)
      case command
      when "audit"
        return usage unless args.empty?
        result = @service.audit!
        @out.puts "visual baseline coverage is complete across #{result.record_count} record(s)"
        result.pending_tasks.each { |id, task| @out.puts "pending: #{id} until task #{task}" }
      when "capture"
        return usage unless args.length == 1
        @out.puts "candidate written to #{@service.capture(args.fetch(0))}"
      when "promote"
        return usage unless args.length == 1
        @out.puts "baseline promoted to #{@service.promote(args.fetch(0))}"
      when "check"
        if args.empty?
          @service.check_all.each do |path, results|
            results.each { |result| print_result(result, prefix: "#{path}: ") }
          end
        elsif args.length == 1
          @service.check(args.fetch(0)).each { |result| print_result(result) }
        else
          return usage
        end
      else
        return usage
      end
      0
    rescue Error => e
      @err.puts "visual-baseline: #{e.message}"
      1
    end

    private

    def print_result(result, prefix: "")
      @out.puts "#{prefix}page #{result.fetch(:page)}: #{result.fetch(:unequal_pixels)} unequal pixels"
      @out.puts "  baseline #{result.fetch(:baseline_sha256)}"
      @out.puts "  candidate #{result.fetch(:candidate_sha256)}"
      @out.puts "  diff #{result.fetch(:diff)}" if result.fetch(:diff)
    end

    def usage
      @err.puts "usage: support/visual-baseline audit | capture RECORD | promote RECORD | check [--package NAME] [--tree DIR] [RECORD]"
      2
    end
  end
end
