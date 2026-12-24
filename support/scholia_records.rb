# frozen_string_literal: true

require "pathname"
require "psych"
require "yaml"

# Readers of the repository records that several gate checkers share: YAML records
# and the target record of each package, which assigns each production file to a layer.
module ScholiaRecords
  class Error < StandardError; end

  ROOT = Pathname.new(__dir__).parent.realpath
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

  # The target units of one package, read from <package>/tests/targets.yaml: each unit
  # with one layer and its path patterns, relative to the folder of the package. The
  # mapping static-gate of a unit belongs to the static gate, which validates it.
  class TargetUnits
    Target = Struct.new(:id, :layer, :paths, :static_gate)

    RECORD = "tests/targets.yaml"
    KEYS = %w[id module layer owns paths static-gate].freeze
    REQUIRED = %w[id layer owns paths].freeze

    def self.load(package_root)
      path = Pathname.new(package_root).join(RECORD)
      data = YamlFile.load(path)
      raise Error, "#{path} must hold exactly the keys schema and targets" unless data.keys.sort == %w[schema targets]
      raise Error, "#{path} must declare schema 1" unless data.fetch("schema") == 1
      raise Error, "#{path}: targets must be a list" unless data.fetch("targets").is_a?(Array)

      new(targets: data.fetch("targets").map.with_index { |raw, index| target(raw, "#{path} target #{index + 1}") })
    end

    # The units of several packages, whose identifiers must differ.
    def self.join(units)
      new(targets: units.flat_map(&:targets))
    end

    def self.target(raw, context)
      raise Error, "#{context} must be a mapping" unless raw.is_a?(Hash)

      unknown = raw.keys - KEYS
      missing = REQUIRED - raw.keys
      raise Error, "#{context} has unknown key(s): #{unknown.join(', ')}" unless unknown.empty?
      raise Error, "#{context} lacks key(s): #{missing.join(', ')}" unless missing.empty?

      id = raw.fetch("id")
      raise Error, "#{context}: unstable target identifier #{id.inspect}" unless id.is_a?(String) && TARGET_ID.match?(id)

      layer = raw.fetch("layer")
      raise Error, "target #{id} has unknown layer #{layer.inspect}" unless LAYERS.include?(layer)

      %w[owns module].each do |key|
        next unless raw.key?(key)
        raise Error, "target #{id}: #{key} must be a nonblank text" unless raw[key].is_a?(String) && !raw[key].strip.empty?
      end
      paths = raw.fetch("paths")
      raise Error, "target #{id}: paths must be a nonempty list" unless paths.is_a?(Array) && !paths.empty?

      paths.each do |pattern|
        raise Error, "target #{id}: path #{pattern.inspect} must be relative to the package folder" unless
          pattern.is_a?(String) && !pattern.empty? && !pattern.start_with?("/") && !pattern.split("/").include?("..")
      end
      static_gate = raw.fetch("static-gate", {})
      raise Error, "target #{id}: static-gate must be a mapping" unless static_gate.is_a?(Hash)

      Target.new(id, layer, paths.freeze, static_gate.freeze)
    end
    private_class_method :target

    attr_reader :targets

    def initialize(targets:)
      @targets = targets.freeze
      ids = targets.map(&:id)
      raise Error, "the target record holds no target unit" if ids.empty?

      repeated = ids.select { |id| ids.count(id) > 1 }.uniq
      raise Error, "the target records repeat identifier(s): #{repeated.join(', ')}" unless repeated.empty?
    end

    def target(id)
      @targets.find { |target| target.id == id }
    end

    # The target whose path pattern matches a path relative to the package folder, or nil.
    def target_for(path)
      matches = @targets.select do |target|
        target.paths.any? { |pattern| File.fnmatch?(pattern, path, File::FNM_PATHNAME) }
      end
      raise Error, "#{path} matches several targets: #{matches.map(&:id).join(', ')}" if matches.length > 1

      matches.first
    end
  end
end
