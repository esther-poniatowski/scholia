# frozen_string_literal: true

require "pathname"
require "psych"
require "yaml"

# Readers of the repository records that several gate checkers share: YAML records
# and the source inventory, whose tables assign each production file to a layer.
module ScholiaRecords
  class Error < StandardError; end

  ROOT = Pathname.new(__dir__).parent.realpath
  INVENTORY_PATH = ROOT.join("docs/internals/source-inventory.md")
  # Text inputs are UTF-8 whatever the locale of the calling process, such as l3build.
  TEXT_ENCODING = "UTF-8"
  TARGET_ID = /\A[a-z][a-z0-9]*(?:-[a-z0-9]+)*\z/
  LAYERS = %w[core features skins adapters].freeze

  class YamlFile
    class << self
      def load(path)
        content = path.binread
        reject_duplicate_keys!(Psych.parse_stream(content), path.to_s)
        data = YAML.safe_load(content, permitted_classes: [], permitted_symbols: [], aliases: false)
        raise Error, "#{path} must hold a mapping" unless data.is_a?(Hash)

        data
      rescue Psych::Exception => e
        raise Error, "invalid YAML in #{path}: #{e.message}"
      end

      private

      def reject_duplicate_keys!(node, context)
        if node.is_a?(Psych::Nodes::Mapping)
          keys = {}
          node.children.each_slice(2) do |key, value|
            raise Error, "#{context} uses a non-scalar mapping key" unless key.is_a?(Psych::Nodes::Scalar)
            raise Error, "#{context} repeats YAML key #{key.value.inspect}" if keys[key.value]

            keys[key.value] = true
            reject_duplicate_keys!(value, context)
          end
        elsif node.respond_to?(:children) && node.children
          node.children.each { |child| reject_duplicate_keys!(child, context) }
        end
      end
    end
  end

  # Reads one Markdown table, identified by the first cell of its header row.
  module MarkdownTable
    module_function

    def rows(lines, first_header)
      header = nil
      rows = []
      lines.each do |line|
        if header.nil?
          header = cells(line) if line.start_with?("| #{first_header} |")
          next
        end
        break unless line.start_with?("|")
        next if line.start_with?("| ---")

        values = cells(line)
        raise Error, "table row has #{values.length} cells, header has #{header.length}: #{line.strip}" unless values.length == header.length

        rows << header.zip(values).to_h
      end
      raise Error, "no table whose header starts with #{first_header.inspect}" if header.nil?

      rows
    end

    def cells(line)
      line.strip.sub(/\A\|/, "").sub(/\|\z/, "").split("|").map(&:strip)
    end

    def code_spans(cell)
      cell.scan(/`([^`]+)`/).flatten
    end
  end

  # The two tables of the source inventory: the current files, which wait for their
  # move, and the target units, each with one layer and its target paths.
  class SourceInventory
    Target = Struct.new(:id, :layer, :paths)

    def self.load(path = INVENTORY_PATH)
      lines = path.each_line(encoding: TEXT_ENCODING).to_a
      current = MarkdownTable.rows(lines, "Current file").map do |row|
        spans = MarkdownTable.code_spans(row.fetch("Current file"))
        raise Error, "current-file row names #{spans.length} paths: #{row.fetch('Current file')}" unless spans.length == 1

        spans.first
      end
      targets = MarkdownTable.rows(lines, "Target identifier").map do |row|
        id = MarkdownTable.code_spans(row.fetch("Target identifier")).first.to_s
        raise Error, "unstable target identifier: #{row.fetch('Target identifier')}" unless TARGET_ID.match?(id)

        layer = row.fetch("Layer")
        raise Error, "target #{id} has unknown layer #{layer.inspect}" unless LAYERS.include?(layer)

        Target.new(id, layer, MarkdownTable.code_spans(row.fetch("Target path")))
      end
      new(current_files: current, targets: targets)
    end

    attr_reader :current_files, :targets

    def initialize(current_files:, targets:)
      @current_files = current_files.freeze
      @targets = targets.freeze
      ids = targets.map(&:id)
      raise Error, "source inventory holds no target unit" if ids.empty?
      raise Error, "source inventory repeats a target identifier" unless ids.uniq.length == ids.length
      raise Error, "source inventory repeats a current file" unless current_files.uniq.length == current_files.length
    end

    def target(id)
      @targets.find { |target| target.id == id }
    end

    # The target whose path pattern matches a repository-relative path, or nil.
    def target_for(path)
      matches = @targets.select do |target|
        target.paths.any? { |pattern| File.fnmatch?(pattern, path, File::FNM_PATHNAME) }
      end
      raise Error, "#{path} matches several targets: #{matches.map(&:id).join(', ')}" if matches.length > 1

      matches.first
    end

    def current_file?(path)
      @current_files.include?(path)
    end
  end
end
