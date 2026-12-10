# frozen_string_literal: true

require "open3"
require "pathname"

require_relative "scholia_records"

# The static gate of the source boundary (docs/internals/source-boundary.md, "Static gate"):
# each production TeX file is scanned for the syntax that its layer must not hold.
module ScholiaStaticBoundary
  Error = ScholiaRecords::Error
  ROOT = ScholiaRecords::ROOT
  GATE_PATH = ROOT.join("tests/static-boundary/gate.yaml")

  Token = Struct.new(:kind, :text, :line)

  # Splits TeX source into control sequences and characters. Text after an unescaped
  # `%` is discarded up to the end of its line. Inside `\ExplSyntaxOn` and after
  # `\ProvidesExpl...`, `_` and `:` are letters of a control-sequence name.
  class Tokenizer
    EXPL_ON = %w[ExplSyntaxOn ProvidesExplPackage ProvidesExplFile ProvidesExplClass].freeze
    LETTER = /[A-Za-z@]/.freeze
    EXPL_LETTER = /[A-Za-z@_:]/.freeze

    def self.tokens(source)
      new(source).tokens
    end

    def initialize(source)
      @chars = source.chars
    end

    def tokens
      tokens = []
      index = 0
      line = 1
      expl = false
      while index < @chars.length
        char = @chars[index]
        if char == "\\"
          index, name = control_sequence(index, expl)
          expl = true if EXPL_ON.include?(name)
          expl = false if name == "ExplSyntaxOff"
          tokens << Token.new(:cs, name, line)
          line += 1 if name == "\n"
        elsif char == "%"
          index += 1 while index < @chars.length && @chars[index] != "\n"
        else
          tokens << Token.new(:char, char, line)
          line += 1 if char == "\n"
          index += 1
        end
      end
      tokens
    end

    private

    def control_sequence(index, expl)
      letter = expl ? EXPL_LETTER : LETTER
      finish = index + 1
      return [finish, ""] if finish >= @chars.length
      return [finish + 1, @chars[finish]] unless letter.match?(@chars[finish])

      finish += 1 while finish < @chars.length && letter.match?(@chars[finish])
      [finish, @chars[(index + 1)...finish].join]
    end
  end

  # One file as a token list, with a text view in which each control sequence is one
  # separator character. Index i of the text view is token i.
  class Source
    SEPARATOR = "\u0001"
    SPACE = [" ", "\t", "\n", "\r"].freeze

    attr_reader :tokens, :text

    def initialize(text)
      @tokens = Tokenizer.tokens(text)
      @text = String.new(capacity: @tokens.length)
      @tokens.each { |token| @text << (token.kind == :cs ? SEPARATOR : token.text) }
    end

    def cs?(index, name = nil)
      token = @tokens[index]
      !token.nil? && token.kind == :cs && (name.nil? || token.text == name)
    end

    def char?(index, char)
      token = @tokens[index]
      !token.nil? && token.kind == :char && token.text == char
    end

    def skip_space(index)
      index += 1 while index < @tokens.length && @tokens[index].kind == :char && SPACE.include?(@tokens[index].text)
      index
    end

    # Index of the `}` that closes the `{` at index, or nil when unbalanced.
    def group_end(index)
      return nil unless char?(index, "{")

      depth = 0
      (index...@tokens.length).each do |position|
        depth += 1 if char?(position, "{")
        depth -= 1 if char?(position, "}")
        return position if depth.zero?
      end
      nil
    end

    # Index after the bracket groups `[...]` that start at index, skipping spaces.
    def skip_brackets(index)
      index = skip_space(index)
      while char?(index, "[")
        depth = 0
        position = index + 1
        while position < @tokens.length
          break if depth.zero? && char?(position, "]")

          depth += 1 if char?(position, "{")
          depth -= 1 if char?(position, "}")
          position += 1
        end
        index = skip_space(position + 1)
      end
      index
    end

    def group_text(first, last)
      @tokens[(first + 1)...last].map { |token| token.kind == :cs ? "\\#{token.text}" : token.text }.join
    end

    def line(index)
      @tokens.fetch(index).line
    end
  end

  # Matchers return [token index, matched text] pairs. Each matcher also lists its
  # literals, written as the static gate writes them, and one planted source per literal.
  # `matches` receives the skin files of the inventory, which only Matchers::SkinImports reads.
  module Matchers
    # Planted source for a control-sequence name; names with `_` or `:` are expl3 names.
    def self.plant(name)
      name.match?(/[_:]/) ? "\\ExplSyntaxOn \\#{name} \\ExplSyntaxOff" : "\\#{name}"
    end

    class ControlSequences
      def initialize(names: [], prefixes: [], signature: nil)
        @names = names
        @prefixes = prefixes
        @signature = signature
      end

      def literals
        (@names + @prefixes).map { |name| "\\#{name}" }
      end

      def plants
        @names.map { |name| Matchers.plant(name) } + @prefixes.map { |prefix| Matchers.plant("#{prefix}x") }
      end

      def matches(source, _skin_files = nil)
        source.tokens.each_with_index.select { |token, _| token.kind == :cs && match?(token.text) }
              .map { |token, index| [index, "\\#{token.text}"] }
      end

      private

      def match?(name)
        return true if @names.include?(name) || @prefixes.any? { |prefix| name.start_with?(prefix) }

        signature = name[/:([A-Za-z]*)\z/, 1]
        !@signature.nil? && !signature.nil? && signature.match?(@signature)
      end
    end

    class Environments
      def initialize(names)
        @names = names
        @forms = names + names.map { |name| "end#{name}" }
      end

      def literals
        @names
      end

      def plants
        @names.map { |name| "\\begin{#{name}}" }
      end

      def matches(source, _skin_files = nil)
        source.tokens.each_index.each_with_object([]) do |index, found|
          token = source.tokens[index]
          next unless token.kind == :cs

          if @forms.include?(token.text)
            found << [index, "\\#{token.text}"]
          elsif %w[begin end].include?(token.text)
            first = source.skip_space(index + 1)
            last = source.group_end(first)
            name = last && source.group_text(first, last).strip
            found << [index, "\\#{token.text}{#{name}}"] if @names.include?(name)
          end
        end
      end
    end

    class Pattern
      attr_reader :literals, :plants

      def initialize(regex, literals: [], plants: [])
        @regex = regex
        @literals = literals
        @plants = plants
      end

      def matches(source, _skin_files = nil)
        found = []
        source.text.scan(@regex) { found << [Regexp.last_match.begin(0), Regexp.last_match[0].strip] }
        found
      end
    end

    # Key names such as `sharp corners`, as words outside control sequences; when
    # `equals` holds, only when `=` follows.
    class Keys < Pattern
      def initialize(names, equals:)
        alternatives = names.map { |name| name.split(" ").map { |word| Regexp.escape(word) }.join("[ \\t~]+") }
        super(/(?<![A-Za-z@])(?:#{alternatives.join('|')})(?![A-Za-z@])#{equals ? '[ \\t~]*=' : ''}/,
              literals: names, plants: names.map { |name| "#{name}=x" })
      end
    end

    class Imports
      COMMANDS = %w[usepackage RequirePackage RequirePackageWithOptions].freeze

      def initialize(packages)
        @packages = packages
      end

      def literals
        @packages
      end

      def plants
        @packages.map { |name| "\\RequirePackage{#{name}}" }
      end

      def matches(source, _skin_files = nil)
        source.tokens.each_index.each_with_object([]) do |index, found|
          next unless COMMANDS.any? { |command| source.cs?(index, command) }

          first = source.skip_brackets(index + 1)
          last = source.group_end(first)
          next if last.nil?

          names = source.group_text(first, last).split(",").map(&:strip)
          (names & @packages).each { |name| found << [index, "\\#{source.tokens[index].text}{#{name}}"] }
        end
      end
    end

    # A command that loads a package or inputs a file, when the name it loads is a file of
    # the skins layer, or a name built from a control sequence, which the scan cannot resolve.
    # A package name `x` loads `x.sty`, and an input name without extension loads `x.tex`.
    class SkinImports
      PACKAGE_COMMANDS = %w[usepackage RequirePackage RequirePackageWithOptions].freeze
      INPUT_COMMANDS = %w[input @@input @input include InputIfFileExists].freeze
      INPUT_PREFIXES = %w[file_input: file_input_raw: file_if_exist_input:].freeze
      # Planted names, which the planted-case tests register as files of the skins layer.
      PLANTED_PACKAGE = "planted-skin"
      PLANTED_INPUT = "planted-skin-part"
      NAME_END = [" ", "\t", "\n", "\r", "{", "}"].freeze

      def literals
        (PACKAGE_COMMANDS + INPUT_COMMANDS + INPUT_PREFIXES).map { |name| "\\#{name}" }
      end

      def plants
        PACKAGE_COMMANDS.map { |name| "\\#{name}{#{PLANTED_PACKAGE}}" } +
          INPUT_COMMANDS.map { |name| "\\#{name}{#{PLANTED_INPUT}}" } +
          INPUT_PREFIXES.map { |prefix| "\\ExplSyntaxOn \\#{prefix}n {#{PLANTED_INPUT}} \\ExplSyntaxOff" }
      end

      def matches(source, skin_files)
        source.tokens.each_index.each_with_object([]) do |index, found|
          token = source.tokens[index]
          next unless token.kind == :cs

          if PACKAGE_COMMANDS.include?(token.text)
            names(source, source.skip_brackets(index + 1), list: true).each do |name|
              report(found, index, token, name, name.include?("\\") || skin_files.include?("#{name}.sty"))
            end
          elsif INPUT_COMMANDS.include?(token.text) || INPUT_PREFIXES.any? { |prefix| token.text.start_with?(prefix) }
            names(source, source.skip_space(index + 1), list: false).each do |name|
              file = File.extname(name).empty? ? "#{name}.tex" : name
              report(found, index, token, name, name.include?("\\") || skin_files.include?(file))
            end
          end
        end
      end

      private

      def report(found, index, token, name, rejected)
        found << [index, "\\#{token.text}{#{name}}"] if rejected
      end

      # The names that the command at index loads: a braced group, a control sequence or,
      # after `\input`, a word ended by a space or a brace.
      def names(source, first, list:)
        if source.char?(first, "{")
          last = source.group_end(first)
          return [] if last.nil?

          text = source.group_text(first, last)
          return [text.strip] unless list

          text.split(",").map(&:strip).reject(&:empty?)
        elsif source.cs?(first)
          ["\\#{source.tokens[first].text}"]
        else
          last = first
          last += 1 while last < source.tokens.length && !source.cs?(last) && !NAME_END.include?(source.tokens[last].text)
          word = source.tokens[first...last].map(&:text).join
          word.empty? ? [] : [word]
        end
      end
    end
  end

  # The file names of the targets of the skins layer, which TeX finds by name alone once
  # the packages are installed.
  class SkinFiles
    def initialize(inventory)
      @patterns = inventory.targets.select { |target| target.layer == "skins" }
                           .flat_map(&:paths).map { |path| File.basename(path) }
    end

    def include?(file)
      @patterns.any? { |pattern| File.fnmatch?(pattern, file) }
    end
  end

  Rule = Struct.new(:scope, :row, :matchers, :exempt_role) do
    def id
      "#{scope}: #{row}"
    end

    def literals
      matchers.flat_map(&:literals)
    end

    def plants
      matchers.flat_map(&:plants)
    end
  end

  CORE_AND_FEATURES = "core and features"
  OUTSIDE_ADAPTERS = "outside adapters"
  ADAPTERS = "adapters"
  SCOPES = { CORE_AND_FEATURES => %w[core features], OUTSIDE_ADAPTERS => %w[core features skins],
             ADAPTERS => %w[adapters] }.freeze
  TEX_UNIT = "pt|pc|in|bp|cm|mm|dd|cc|sp|em|ex|mu|px|nd|nc"
  FONT_SIZES = %w[tiny scriptsize footnotesize small normalsize large Large LARGE huge Huge].freeze
  ASSET_SUFFIXES = %w[pdf png svg jpg jpeg eps].freeze
  # The commands that take the name of a control sequence as text: the primitives, the
  # kernel commands and every such command of etoolbox. An expl3 function with an argument
  # of type `c` or `v` matches through its signature.
  NAME_BUILDERS = %w[
    csname ifcsname cs:w @namedef @nameuse @ifundefined UseName ExpandArgs
    csdef csgdef csedef csxdef csuse cslet csletcs letcs csundef csgundef csshow csmeaning csexpandonce
    csappto csgappto cseappto csxappto cspreto csgpreto csepreto csxpreto
    protected@csedef protected@csxdef protected@cseappto protected@csxappto protected@csepreto protected@csxpreto
    csnumdef csnumgdef csdimdef csdimgdef csgluedef csgluegdef csmudef csmugdef
    ifcsdef ifcsundef ifcsvoid ifcsempty ifcsmacro ifcsprefix ifcsparam ifcsprotected ifcsltxprotect
    ifcscounter ifcslength ifcsdimen ifcsstring ifcsequal ifcsstrequal
    listcsadd listcseadd listcsgadd listcsxadd listcsremove listcsgremove dolistcsloop forlistcsloop
    ifinlistcs xifinlistcs
  ].freeze

  def self.cs(*names, prefixes: [])
    Matchers::ControlSequences.new(names: names, prefixes: prefixes)
  end

  def self.keys(names, equals:)
    Matchers::Keys.new(names, equals: equals)
  end

  # One rule per row of the three tables of the static gate, with the font-size
  # alternative and the runtime-name rule that the text of the gate adds.
  RULES = [
    Rule.new(CORE_AND_FEATURES, "Color definition", [
      cs("definecolor", "providecolor", "colorlet", "definecolors", "providecolors", "definecolorset",
         "providecolorset", "definecolorseries", prefixes: %w[color_set color_model_new])
    ]),
    Rule.new(CORE_AND_FEATURES, "Color use", [
      cs("color", "textcolor", "colorbox", "fcolorbox", "pagecolor", "nopagecolor", "normalcolor",
         prefixes: %w[color_select color_fill color_stroke])
    ]),
    Rule.new(CORE_AND_FEATURES, "Length", [
      Matchers::Pattern.new(/(?<![A-Za-z0-9.@])[-+]?(?:\d+(?:\.\d*)?|\.\d+)[ \t~]*(?:true[ \t~]*)?(?:#{TEX_UNIT})(?![A-Za-z@])/,
                            plants: ["x=.5em"]),
      cs("newlength", "setlength", "addtolength", "newdimen", "newskip", "settowidth", "settoheight", "settodepth",
         "settototalheight",
         prefixes: %w[dim_new dim_set dim_gset dim_const dim_add dim_gadd dim_sub dim_gsub
                      skip_new skip_set skip_gset skip_const skip_add skip_gadd skip_sub skip_gsub])
    ]),
    Rule.new(CORE_AND_FEATURES, "Horizontal spacing", [
      cs("hspace", "hskip", "kern", "mkern", "quad", "qquad", "enskip", "enspace", "thinspace", "negthinspace",
         "hfill", "hfil", "hss", "hglue", "hphantom", "mskip", ",", ";", "!",
         prefixes: %w[skip_horizontal tex_hskip tex_kern])
    ]),
    Rule.new(CORE_AND_FEATURES, "Vertical spacing", [
      cs("vspace", "vskip", "raisebox", "smallskip", "medskip", "bigskip", "vfill", "vfil", "vss", "vglue",
         "addvspace", "vphantom", "raise", "lower",
         prefixes: %w[skip_vertical tex_vskip box_move_up box_move_down])
    ]),
    Rule.new(CORE_AND_FEATURES, "Drawing command", [
      cs("rule", "hrule", "vrule", "hrulefill", "dotfill", "leaders", "fbox", "framebox",
         prefixes: %w[tikz pgf tcb draw_])
    ]),
    Rule.new(CORE_AND_FEATURES, "Drawing environment", [Matchers::Environments.new(%w[tikzpicture tcolorbox picture])]),
    Rule.new(CORE_AND_FEATURES, "Box constructor A", [
      cs("newtcolorbox", "renewtcolorbox", "providetcolorbox", "DeclareTColorBox", "NewTColorBox", "RenewTColorBox",
         "ProvideTColorBox", "DeclareTotalTColorBox", "NewTotalTColorBox", "RenewTotalTColorBox", "ProvideTotalTColorBox")
    ]),
    Rule.new(CORE_AND_FEATURES, "Box constructor B", [
      cs("newtcbox", "renewtcbox", "tcbox", "DeclareTCBox", "NewTCBox", "RenewTCBox", "ProvideTCBox",
         "DeclareTotalTCBox", "NewTotalTCBox", "RenewTotalTCBox", "ProvideTotalTCBox")
    ]),
    Rule.new(CORE_AND_FEATURES, "Box color key", [
      keys(%w[colback colframe coltext coltitle colbacktitle colupper collower colbacklower opacityback opacityframe],
           equals: true)
    ], :key_name_declarers),
    Rule.new(CORE_AND_FEATURES, "Box rule key", [
      keys(["boxrule", "arc", "outer arc", "sharp corners", "leftrule", "rightrule", "toprule", "bottomrule", "titlerule"],
           equals: false)
    ], :key_name_declarers),
    Rule.new(CORE_AND_FEATURES, "Box spacing key A", [
      keys(["boxsep", "left", "right", "top", "before skip", "after skip"], equals: true)
    ], :key_name_declarers),
    Rule.new(CORE_AND_FEATURES, "Box spacing key B", [
      keys(%w[bottom lefttitle righttitle toptitle bottomtitle leftupper rightupper leftlower rightlower], equals: true)
    ], :key_name_declarers),
    Rule.new(CORE_AND_FEATURES, "Box skin key", [
      keys(["enhanced", "breakable", "boxed title style", "attach boxed title", "frame hidden", "drop shadow",
            "borderline"], equals: false)
    ], :key_name_declarers),
    Rule.new(CORE_AND_FEATURES, "Table color", [
      cs("rowcolor", "arrayrulecolor", "cellcolor", "rowcolors", "columncolor", "doublerulesepcolor")
    ]),
    Rule.new(CORE_AND_FEATURES, "Font family", [cs("rmfamily", "sffamily", "ttfamily", "textrm", "textsf", "texttt")]),
    Rule.new(CORE_AND_FEATURES, "Font series", [cs("mdseries", "bfseries", "textmd", "textbf", "boldmath", "unboldmath")]),
    Rule.new(CORE_AND_FEATURES, "Font shape", [
      cs("upshape", "itshape", "slshape", "scshape", "textup", "textit", "textsl", "textsc")
    ]),
    Rule.new(CORE_AND_FEATURES, "Font selector", [
      cs("fontfamily", "fontseries", "fontshape", "fontsize", "selectfont", "usefont", "normalfont", "fontspec",
         "setmainfont", "setsansfont", "setmonofont", "newfontfamily")
    ]),
    Rule.new(CORE_AND_FEATURES, "Font size", [cs(*FONT_SIZES)]),
    Rule.new(CORE_AND_FEATURES, "Asset command", [
      cs("includegraphics", "includepdf", "pdfximage", "pdfrefximage", "saveimageresource", "useimageresource",
         "XeTeXpicfile", "XeTeXpdffile", prefixes: %w[graphics_include]),
      Matchers::Pattern.new(%r{(?<![A-Za-z0-9@._/-])icons/}, literals: ["icons/"], plants: ["\\input{icons/arrow}"])
    ]),
    Rule.new(CORE_AND_FEATURES, "Asset suffix", [
      Matchers::Pattern.new(/(?<=[A-Za-z0-9_-])\.(?:#{ASSET_SUFFIXES.join('|')})(?![A-Za-z0-9])/,
                            literals: ASSET_SUFFIXES.map { |suffix| ".#{suffix}" },
                            plants: ASSET_SUFFIXES.map { |suffix| "{logo.#{suffix}}" })
    ]),
    Rule.new(CORE_AND_FEATURES, "Import", [
      Matchers::Imports.new(%w[xcolor color tikz pgf pgfplots tcolorbox graphicx graphics l3draw]),
      cs("usetikzlibrary", "usepgflibrary", "usepgfplotslibrary", "tcbuselibrary")
    ]),
    Rule.new(CORE_AND_FEATURES, "Runtime name",
             [Matchers::ControlSequences.new(names: NAME_BUILDERS, signature: /[cv]/)], :name_builders),
    Rule.new(OUTSIDE_ADAPTERS, "Beamer", [
      cs("frametitle", "framesubtitle", "pause", "onslide", "only", "uncover", "visible", "invisible", "alt",
         "temporal", "againframe", "mode", "usetheme", "usecolortheme", "usefonttheme", "useinnertheme",
         "useoutertheme", "AtBeginSection", "AtBeginSubsection",
         prefixes: %w[beamer setbeamer usebeamer insertframe insertshort insertsection insertsubsection inserttitle
                      insertsubtitle insertauthor insertdate insertinstitute insertpagenumber inserttotal])
    ]),
    Rule.new(OUTSIDE_ADAPTERS, "Page style", [
      cs("pagestyle", "thispagestyle", "markboth", "markright", "lhead", "chead", "rhead", "lfoot", "cfoot", "rfoot",
         prefixes: %w[fancy ps@])
    ]),
    Rule.new(OUTSIDE_ADAPTERS, "Section style", [
      cs("titleformat", "titlespacing", "titlelabel", "titlecontents", "@startsection", "@seccntformat",
         "allsectionsfont", "sectionfont", "subsectionfont")
    ]),
    Rule.new(OUTSIDE_ADAPTERS, "Page geometry", [
      cs("geometry", "newgeometry", "restoregeometry", "savegeometry", "loadgeometry", "enlargethispage", "typearea",
         "areaset")
    ]),
    Rule.new(OUTSIDE_ADAPTERS, "Class call", [
      cs("@ifclassloaded", "@ifclasswith", "@ifclasslater", prefixes: %w[IfClassLoaded IfClassAtLeast])
    ], :adapter_registries),
    Rule.new(OUTSIDE_ADAPTERS, "Import", [
      Matchers::Imports.new(%w[beamer beamerarticle fancyhdr scrlayer-scrpage titlesec titletoc titleps sectsty
                               geometry typearea])
    ]),
    Rule.new(ADAPTERS, "Skin import", [Matchers::SkinImports.new])
  ].freeze

  # The definitions of a file and the token range of each body, so that a runtime name
  # can be attributed to the interfaces whose bodies enclose it.
  class Definitions
    Definition = Struct.new(:name, :first, :last)

    DEF = %w[def gdef edef xdef].freeze
    NEWCOMMAND = %w[newcommand renewcommand providecommand DeclareRobustCommand].freeze
    DOCUMENT_COMMAND = /\A(?:New|Renew|Provide|Declare)(?:Expandable)?DocumentCommand\z/.freeze
    ENVIRONMENT = %w[newenvironment renewenvironment].freeze
    DOCUMENT_ENVIRONMENT = /\A(?:New|Renew|Provide|Declare)DocumentEnvironment\z/.freeze
    EXPL_DEFINITION = /\Acs_g?(?:new|set)(?:_protected)?(?:_nopar)?:N/.freeze

    attr_reader :all

    def initialize(source)
      @source = source
      @all = []
      source.tokens.each_with_index do |token, index|
        read(token.text, index) if token.kind == :cs
      end
    end

    def names
      @all.map(&:name).uniq
    end

    def enclosing(index)
      @all.select { |definition| definition.first < index && index < definition.last }.map(&:name)
    end

    private

    def read(command, index)
      if DEF.include?(command) || EXPL_DEFINITION.match?(command)
        name, after = name_at(index + 1)
        add(name, first_group(after)) if name
      elsif NEWCOMMAND.include?(command)
        after = @source.skip_space(index + 1)
        after += 1 if @source.char?(after, "*")
        name, after = name_at(after)
        add(name, @source.skip_brackets(after)) if name
      elsif DOCUMENT_COMMAND.match?(command)
        name, after = name_at(index + 1)
        add(name, after_group(@source.skip_space(after))) if name
      elsif ENVIRONMENT.include?(command) || DOCUMENT_ENVIRONMENT.match?(command)
        name, after = name_at(index + 1)
        return unless name

        after = DOCUMENT_ENVIRONMENT.match?(command) ? after_group(@source.skip_space(after)) : @source.skip_brackets(after)
        first = @source.skip_space(after)
        add(name, first)
        last = @source.group_end(first)
        add(name, @source.skip_space(last + 1)) if last
      end
    end

    # The defined name at index: a control sequence, or the text of a group.
    def name_at(index)
      index = @source.skip_space(index)
      return [@source.tokens[index].text, index + 1] if @source.cs?(index)

      last = @source.group_end(index)
      return nil unless last

      text = @source.group_text(index, last).strip
      [text.sub(/\A\\/, ""), last + 1]
    end

    def first_group(index)
      index += 1 until index >= @source.tokens.length || @source.char?(index, "{")
      index
    end

    def after_group(index)
      last = @source.group_end(index)
      last ? @source.skip_space(last + 1) : index
    end

    def add(name, first)
      first = @source.skip_space(first)
      last = @source.group_end(first)
      @all << Definition.new(name, first, last) if last
    end
  end

  Allowance = Struct.new(:target, :interface, :reason) do
    def name
      interface.sub(/\A\\/, "")
    end
  end

  # tests/static-boundary/gate.yaml: the roots outside the production files, the
  # targets that may declare key names, the adapter registries that may test the
  # document class, and the allowlist of runtime-name builders.
  class Gate
    KEYS = %w[schema outside-production key-name-declarers adapter-registries name-builders].freeze

    attr_reader :inventory, :outside_production, :key_name_declarers, :adapter_registries, :name_builders

    def self.load(inventory:, path: GATE_PATH)
      data = ScholiaRecords::YamlFile.load(path)
      unknown = data.keys - KEYS
      missing = KEYS - data.keys
      raise Error, "#{path} has unknown key(s): #{unknown.join(', ')}" unless unknown.empty?
      raise Error, "#{path} lacks key(s): #{missing.join(', ')}" unless missing.empty?
      raise Error, "#{path} must declare schema 1" unless data.fetch("schema") == 1

      allowances = Array(data.fetch("name-builders")).map do |entry|
        raise Error, "#{path}: each name-builder entry needs target, interface and reason" unless
          entry.is_a?(Hash) && entry.keys.sort == %w[interface reason target] &&
          entry.values.all? { |value| value.is_a?(String) && !value.strip.empty? }

        Allowance.new(entry.fetch("target"), entry.fetch("interface"), entry.fetch("reason"))
      end
      new(inventory: inventory, outside_production: Array(data.fetch("outside-production")),
          key_name_declarers: Array(data.fetch("key-name-declarers")),
          adapter_registries: Array(data.fetch("adapter-registries")), name_builders: allowances)
    end

    def initialize(inventory:, outside_production:, key_name_declarers:, adapter_registries:, name_builders:)
      @inventory = inventory
      @outside_production = outside_production.freeze
      @key_name_declarers = key_name_declarers.freeze
      @adapter_registries = adapter_registries.freeze
      @name_builders = name_builders.freeze
      outside_production.each do |root|
        raise Error, "outside-production root must be a relative folder ending in /: #{root}" unless
          root.is_a?(String) && root.end_with?("/") && !root.start_with?("/")
      end
      key_name_declarers.each { |id| require_layer(inventory, id, %w[core], "key-name declarer") }
      adapter_registries.each { |id| require_layer(inventory, id, %w[core], "adapter registry") }
      name_builders.each { |entry| require_layer(inventory, entry.target, %w[core features], "name-builder entry") }
      keys = name_builders.map { |entry| [entry.target, entry.name] }
      raise Error, "the name-builder allowlist repeats an entry" unless keys.uniq.length == keys.length
    end

    def exempt?(rule, target_id)
      case rule.exempt_role
      when :key_name_declarers then @key_name_declarers.include?(target_id)
      when :adapter_registries then @adapter_registries.include?(target_id)
      else false
      end
    end

    def allowances_for(target_id)
      @name_builders.select { |entry| entry.target == target_id }
    end

    private

    def require_layer(inventory, id, layers, context)
      target = inventory.target(id)
      raise Error, "#{context} names unknown target #{id}" if target.nil?
      raise Error, "#{context} names target #{id} of layer #{target.layer}, not #{layers.join(' or ')}" unless
        layers.include?(target.layer)
    end
  end

  Finding = Struct.new(:path, :line, :rule, :text) do
    def to_s
      "#{path}:#{line}: #{rule}: #{text}"
    end
  end

  # Scans one file of a known target.
  class Scanner
    ScanResult = Struct.new(:findings, :definitions, :used_allowances)

    def initialize(gate:, rules: RULES)
      @gate = gate
      @rules = rules
      @skin_files = SkinFiles.new(gate.inventory)
    end

    def scan(text, target:, path:)
      source = Source.new(text)
      definitions = Definitions.new(source)
      used = []
      findings = []
      @rules.each do |rule|
        next unless SCOPES.fetch(rule.scope).include?(target.layer)
        next if @gate.exempt?(rule, target.id)

        rule.matchers.flat_map { |matcher| matcher.matches(source, @skin_files) }.uniq.sort.each do |index, matched|
          if rule.exempt_role == :name_builders
            allowance = allowance_for(target.id, definitions.enclosing(index))
            if allowance
              used << allowance
              next
            end
          end
          findings << Finding.new(path, source.line(index), rule.id, matched)
        end
      end
      ScanResult.new(findings, definitions.names, used.uniq)
    end

    private

    def allowance_for(target_id, enclosing)
      @gate.allowances_for(target_id).find { |entry| enclosing.include?(entry.name) }
    end
  end

  # Lists the production TeX files: every tracked or untracked, unignored `.sty` and
  # `.tex` file outside the declared roots.
  class ProductionFiles
    def initialize(root:, outside_production:)
      @root = root
      @outside_production = outside_production
    end

    def paths
      output, status = Open3.capture2("git", "ls-files", "-z", "--cached", "--others", "--exclude-standard",
                                      "--", "*.sty", "*.tex", chdir: @root.to_s)
      raise Error, "git ls-files failed in #{@root}" unless status.success?

      output.split("\0").uniq.select { |path| @root.join(path).file? }
            .reject { |path| @outside_production.any? { |root| path.start_with?(root) } }.sort
    end
  end

  Result = Struct.new(:scanned, :pending, :findings)

  class Checker
    def initialize(inventory:, gate:, root: ROOT, files: nil)
      @inventory = inventory
      @gate = gate
      @root = root
      @files = files || ProductionFiles.new(root: root, outside_production: gate.outside_production)
      @scanner = Scanner.new(gate: gate)
    end

    def check
      scanned = []
      pending = []
      unassigned = []
      findings = []
      defined = Hash.new { |hash, key| hash[key] = [] }
      used = []
      @files.paths.each do |path|
        target = @inventory.target_for(path)
        if target
          result = @scanner.scan(@root.join(path).read(encoding: ScholiaRecords::TEXT_ENCODING), target: target, path: path)
          scanned << path
          findings.concat(result.findings)
          defined[target.id].concat(result.definitions)
          used.concat(result.used_allowances)
        elsif @inventory.current_file?(path)
          pending << path
        else
          unassigned << path
        end
      end
      raise Error, "production file(s) that the source inventory does not assign: #{unassigned.join(', ')}" unless unassigned.empty?

      verify_allowances!(defined, used)
      Result.new(scanned, pending, findings)
    end

    private

    def verify_allowances!(defined, used)
      @gate.name_builders.each do |entry|
        unless defined.key?(entry.target)
          raise Error, "name-builder entry #{entry.interface} names target #{entry.target}, which has no production file"
        end
        unless defined.fetch(entry.target).include?(entry.name)
          raise Error, "name-builder entry #{entry.interface} is not defined in target #{entry.target}"
        end
        raise Error, "name-builder entry #{entry.interface} of #{entry.target} encloses no runtime name" unless used.include?(entry)
      end
    end
  end

  class CLI
    def initialize(out: $stdout, err: $stderr, checker: nil)
      @out = out
      @err = err
      @checker = checker
    end

    def run(arguments)
      return usage unless arguments == ["check"]

      result = checker.check
      result.findings.each { |finding| @out.puts finding }
      @out.puts "static boundary: #{result.scanned.length} production file(s) scanned, " \
                "#{result.pending.length} pending their move, #{result.findings.length} finding(s)"
      result.findings.empty? ? 0 : 1
    rescue Error => e
      @err.puts "static-boundary: #{e.message}"
      1
    end

    private

    def checker
      @checker ||= begin
        inventory = ScholiaRecords::SourceInventory.load
        Checker.new(inventory: inventory, gate: Gate.load(inventory: inventory))
      end
    end

    def usage
      @err.puts "usage: scripts/static-boundary check"
      2
    end
  end
end
