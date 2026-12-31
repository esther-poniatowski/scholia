# frozen_string_literal: true

require "minitest/autorun"
require "open3"
require "pathname"
require "stringio"
require "tmpdir"

require_relative "../static_boundary"

class StaticBoundaryTest < Minitest::Test
  include ScholiaStaticBoundary

  Target = ScholiaRecords::TargetUnits::Target
  TargetUnits = ScholiaRecords::TargetUnits
  SOURCE_BOUNDARY = ScholiaRecords::ROOT.join("docs/internals/source-boundary.md")

  # Targets of several layers, with paths relative to a package folder.
  INVENTORY = TargetUnits.new(
    targets: [
      Target.new("core-registry", "core", ["src/core/scholia-core.sty"], {}),
      Target.new("core-keys", "core", ["src/core/scholia-core-keys.tex"], {}),
      Target.new("core-skin-interface", "core", ["src/core/scholia-core-skins.tex"], {}),
      Target.new("blocks-grammar", "features", ["src/blocks/scholia-blocks.sty"], {}),
      Target.new("scholia-strings", "features", ["src/i18n/strings-*.tex"], {}),
      Target.new("skin-card", "skins", ["src/skins/scholia-classic-card.tex"], {}),
      # The files that the planted cases of the skin-import row load.
      Target.new("skin-planted", "skins", ["src/planted-skin.sty", "src/planted-skin-part.tex"], {}),
      Target.new("paideia-article", "adapters", ["src/adapters/paideia-article.sty"], {})
    ]
  )

  EXPL_ON = "\\ExplSyntaxOn "
  EXPL_OFF = " \\ExplSyntaxOff"

  # For each row: source that the row rejects, and a near neighbour that it admits.
  ROW_CASES = {
    "core and features: Color definition" => ["\\colorlet{a}{b}", "\\colorletter{a}"],
    "core and features: Color use" => ["\\textcolor{scholia-warning}{x}", "\\colorful"],
    "core and features: Length" => ["x=.5em", "\\setcounter{x}{2} page 2 included 2\\baselineskip"],
    "core and features: Horizontal spacing" => ["\\hskip\\fill", "\\kernel"],
    "core and features: Vertical spacing" => ["\\raisebox{\\depth}{x}", "\\vspacing"],
    "core and features: Drawing command" => ["\\tcbset{}", "\\mytikzstyle"],
    "core and features: Drawing environment" => ["\\begin{tikzpicture}\\end{tikzpicture}", "\\begin{tikzcd}a\\end{tikzcd}"],
    "core and features: Box constructor A" => ["\\newtcolorbox{x}{}", "\\newtcolorboxlist"],
    "core and features: Box constructor B" => ["\\renewtcbox{\\x}{}", "\\newtcboxes"],
    "core and features: Box color key" => ["colback=white", "mycolback=white, colback"],
    "core and features: Box rule key" => ["[sharp corners]", "arcs \\arc"],
    "core and features: Box spacing key A" => ["top=\\z@", "leftmargin=x, \\left= , top level"],
    "core and features: Box spacing key B" => ["lefttitle = \\z@", "bottomline=x"],
    "core and features: Box skin key" => ["boxed title style={}", "unbreakable, boxed title"],
    "core and features: Table color" => ["\\cellcolor{x}", "\\cellcolorname"],
    "core and features: Font family" => ["\\sffamily", "\\familydefault"],
    "core and features: Font series" => ["\\bfseries", "\\seriesdefault"],
    "core and features: Font shape" => ["\\scshape", "\\shapedefault"],
    "core and features: Font selector" => ["\\fontseries{b}", "\\fontname"],
    "core and features: Font size" => ["\\footnotesize", "\\tinyurl"],
    "core and features: Asset command" => ["\\input{icons/arrow}", "\\input{myicons/arrow}\\scholiaicon{arrow}"],
    "core and features: Asset suffix" => ["{logo.svg}", "logo.pdfx \\pdfoutput"],
    "core and features: Import" => ["\\RequirePackage[table]{amsmath, xcolor}", "\\RequirePackage{tikz-cd}"],
    "core and features: Runtime name" => [
      "#{EXPL_ON}\\cs_new:cpn {x} {}#{EXPL_OFF}",
      "\\endcsname #{EXPL_ON}\\cs_new:Npn \\x: {}#{EXPL_OFF}"
    ],
    "outside adapters: Beamer" => ["\\setbeamertemplate{x}{}", "\\mybeamer"],
    "outside adapters: Page style" => ["\\fancyhead{}", "\\pagestylename"],
    "outside adapters: Section style" => ["\\titleformat{\\section}{}{}{}{}", "\\titleformats"],
    "outside adapters: Page geometry" => ["\\newgeometry{}", "\\geometryname"],
    "outside adapters: Class call" => ["\\@ifclassloaded{beamer}{}{}", "\\@ifpackageloaded{beamer}{}{}"],
    "outside adapters: Import" => ["\\usepackage{geometry}", "\\usepackage{amsmath}"],
    "adapters: Skin import" => [
      "\\RequirePackage[draft]{amsmath, planted-skin}",
      "\\RequirePackage{scholia-classic-card}\\input{planted-skin}\\IfFileExists{scholia-classic-card}{}{}" \
      "#{EXPL_ON}\\file_input_stop:#{EXPL_OFF}"
    ]
  }.freeze

  # A layer inside the scope of each table, and a layer outside it.
  SCOPE_TARGETS = {
    CORE_AND_FEATURES => { inside: %w[core-registry blocks-grammar], outside: %w[skin-card paideia-article] },
    OUTSIDE_ADAPTERS => { inside: %w[core-registry blocks-grammar skin-card], outside: %w[paideia-article] },
    ADAPTERS => { inside: %w[paideia-article], outside: %w[core-registry blocks-grammar skin-card] }
  }.freeze

  def gate(name_builders: [])
    Gate.new(inventory: INVENTORY,
             key_name_declarers: %w[core-keys core-skin-interface], adapter_registries: %w[core-registry],
             name_builders: name_builders)
  end

  def scan(text, target_id, gate: self.gate)
    Scanner.new(gate: gate).scan(text, target: INVENTORY.target(target_id), path: "planted.sty")
  end

  def rows(text, target_id, gate: self.gate)
    scan(text, target_id, gate: gate).findings.map(&:rule)
  end

  # The rows of the first Markdown table at or after the line with index `start` whose
  # header row begins with the cell `first_header`, each as a mapping from header to cell.
  def table_rows(lines, start, first_header)
    first = (start...lines.length).find { |index| lines[index].start_with?("| #{first_header} |") }
    header = cells(lines[first])
    lines[(first + 2)..].take_while { |line| line.start_with?("|") }.map { |line| header.zip(cells(line)).to_h }
  end

  def cells(line)
    line.strip.sub(/\A\|/, "").sub(/\|\z/, "").split("|").map(&:strip)
  end

  # The rows of the three tables of the static gate, each with the code spans of its
  # rejected syntax, apart from the `=` that follows a key.
  def documented_rows
    lines = SOURCE_BOUNDARY.read(encoding: ScholiaRecords::TEXT_ENCODING).lines
    { "Core and feature files must not contain" => CORE_AND_FEATURES, "Files outside adapters must not contain" => OUTSIDE_ADAPTERS,
      "Adapter files must not contain" => ADAPTERS }
      .flat_map do |lead, scope|
        start = lines.index { |line| line.start_with?(lead) }
        table_rows(lines, start, "Class").map do |row|
          ["#{scope}: #{row.fetch('Class')}", row.fetch("Rejected syntax").scan(/`([^`]+)`/).flatten - ["="]]
        end
      end.to_h
  end

  def documented_font_sizes
    text = SOURCE_BOUNDARY.read(encoding: ScholiaRecords::TEXT_ENCODING)
    text[/Font-size commands match[^`]*```text\n([^\n]+)\n```/, 1].split("|")
  end

  def test_rules_cover_every_documented_row
    undocumented = ["#{CORE_AND_FEATURES}: Font size", "#{CORE_AND_FEATURES}: Runtime name"]
    assert_equal documented_rows.keys.sort, (RULES.map(&:id) - undocumented).sort
    RULES.each do |rule|
      next if undocumented.include?(rule.id)

      assert_equal documented_rows.fetch(rule.id).sort, rule.literals.sort, rule.id
    end
    assert_equal documented_font_sizes, FONT_SIZES
  end

  def test_every_rule_has_planted_cases
    assert_equal RULES.map(&:id).sort, ROW_CASES.keys.sort
  end

  def inside_targets(rule)
    SCOPE_TARGETS.fetch(rule.scope).fetch(:inside).reject { |target| gate.exempt?(rule, target) }
  end

  def test_each_row_rejects_its_planted_case_inside_its_scope
    RULES.each do |rule|
      rejected = ROW_CASES.fetch(rule.id).first
      inside_targets(rule).each do |target|
        assert_includes rows(rejected, target), rule.id, "#{rule.id} in #{target}"
      end
    end
  end

  def test_each_row_rejects_every_member_of_its_class
    RULES.each do |rule|
      refute_empty rule.plants, rule.id
      rule.plants.each do |plant|
        assert_includes rows(plant, inside_targets(rule).first), rule.id, "#{rule.id}: #{plant}"
      end
    end
  end

  def test_each_row_admits_its_planted_case_outside_its_scope
    RULES.each do |rule|
      rejected = ROW_CASES.fetch(rule.id).first
      SCOPE_TARGETS.fetch(rule.scope).fetch(:outside).each do |target|
        refute_includes rows(rejected, target), rule.id, "#{rule.id} in #{target}"
      end
    end
  end

  def test_each_row_admits_its_near_neighbour
    RULES.each do |rule|
      admitted = ROW_CASES.fetch(rule.id).last
      SCOPE_TARGETS.fetch(rule.scope).fetch(:inside).each do |target|
        refute_includes rows(admitted, target), rule.id, "#{rule.id} near neighbour in #{target}"
      end
    end
  end

  def test_scan_discards_comments_but_not_escaped_percent_signs
    assert_empty rows("% \\color{red}", "core-registry")
    assert_includes rows("100\\%\\color{red}", "core-registry"), "#{CORE_AND_FEATURES}: Color use"
    assert_empty rows("\\\\% \\color{red}", "core-registry")
  end

  def test_scan_includes_macro_bodies_and_the_right_side_of_let
    body = "\\newcommand\\scholiawarn[1]{\\textcolor{scholia-warning}{#1}}"
    assert_includes rows(body, "blocks-grammar"), "#{CORE_AND_FEATURES}: Color use"
    finding = scan("\\ProvidesPackage{x}\n\\let\\localcolor\\color\n", "core-registry").findings.first
    assert_equal [2, "\\color"], [finding.line, finding.text]
  end

  def test_key_name_declarers_may_name_keys_but_hold_no_other_rejected_syntax
    key_rows = RULES.select { |rule| rule.exempt_role == :key_name_declarers }.map(&:id)
    %w[core-keys core-skin-interface].each do |target|
      assert_empty rows("breakable, colback=, sharp corners", target)
      assert_includes rows("breakable, \\color{red}", target), "#{CORE_AND_FEATURES}: Color use"
    end
    assert_equal ["#{CORE_AND_FEATURES}: Box skin key"], rows("breakable", "core-registry") & key_rows
  end

  def test_adapter_registries_may_call_class_tests_but_hold_no_other_rejected_syntax
    class_call = "#{OUTSIDE_ADAPTERS}: Class call"
    assert_empty rows("\\@ifclassloaded{beamer}{\\RequirePackage{paideia-beamer}}{}", "core-registry")
    assert_includes rows("\\@ifclassloaded{beamer}{}{}\\setbeamertemplate{x}{}", "core-registry"),
                    "#{OUTSIDE_ADAPTERS}: Beamer"
    %w[core-keys blocks-grammar skin-card].each do |target|
      assert_includes rows("\\IfClassLoadedTF{beamer}{}{}", target), class_call, target
    end
    assert_empty rows("\\@ifclassloaded{beamer}{}{}", "paideia-article")
  end

  def test_skin_imports_resolve_names_through_the_skins_layer
    skin_import = "#{ADAPTERS}: Skin import"
    [
      "\\input{scholia-classic-card}",
      "\\input scholia-classic-card.tex\\relax",
      "\\input{\\skinfile}",
      "\\RequirePackage\\skinpackage",
      "#{EXPL_ON}\\file_input:V \\l_skin_tl#{EXPL_OFF}"
    ].each do |text|
      assert_includes rows(text, "paideia-article"), skin_import, text
    end
    ["\\input{scholia-classic-card.sty}", "\\input paideia-article\\relax", "% \\input{scholia-classic-card}"].each do |text|
      refute_includes rows(text, "paideia-article"), skin_import, text
    end
  end

  def allowance(interface = "\\scholiaDeclareRole", target: "core-registry")
    Allowance.new(target, interface, "builds the names of each declared role")
  end

  def test_runtime_names_pass_only_inside_an_allowlisted_interface
    text = "\\newcommand\\scholiaDeclareRole[1]{\\expandafter\\def\\csname #1box\\endcsname{}}\n" \
           "\\def\\other{\\@nameuse{x}}\n"
    result = scan(text, "core-registry", gate: gate(name_builders: [allowance]))
    assert_equal [[2, "\\@nameuse"]], result.findings.map { |finding| [finding.line, finding.text] }
    assert_equal [allowance], result.used_allowances
    assert_equal 2, scan(text, "core-registry").findings.length
    assert_empty rows(text, "skin-card")
  end

  def test_allowlist_rejects_entries_outside_core_and_features
    error = assert_raises(Error) { gate(name_builders: [allowance(target: "skin-card")]) }
    assert_match(/layer skins/, error.message)
  end

  FakeFiles = Struct.new(:paths)

  def check_files(files, gate: self.gate)
    Dir.mktmpdir do |directory|
      root = Pathname.new(directory)
      files.each do |path, text|
        root.join(path).dirname.mkpath
        root.join(path).write(text)
      end
      Checker.new(inventory: INVENTORY, gate: gate, root: root, files: FakeFiles.new(files.keys)).check
    end
  end

  def test_allowlist_rejects_undefined_unused_and_fileless_interfaces
    defined_unused = { "src/core/scholia-core.sty" => "\\newcommand\\scholiaDeclareRole{}" }
    undefined = { "src/core/scholia-core.sty" => "\\newcommand\\other{}" }
    {
      defined_unused => /encloses no runtime name/,
      undefined => /is not defined in target core-registry/,
      {} => /has no production file/
    }.each do |files, message|
      error = assert_raises(Error) { check_files(files, gate: gate(name_builders: [allowance])) }
      assert_match message, error.message
    end
  end

  def git(root, *arguments)
    _, status = Open3.capture2e("git", *arguments, chdir: root.to_s)
    assert status.success?, "git #{arguments.join(' ')}"
  end

  # The production files of a package are the TeX files of its folder src/; a file of
  # src/ that no target assigns fails the gate.
  def test_only_the_files_of_src_are_production_files
    Dir.mktmpdir do |directory|
      root = Pathname.new(directory).join("scholia")
      root.mkpath
      git(root, "init", "--quiet")
      {
        "tests/test-core.tex" => "\\color{red}",
        "doc/demo.tex" => "\\color{red}",
        "stray.sty" => "\\color{red}",
        "src/core/scholia-core.sty" => "\\color{red}"
      }.each do |path, text|
        root.join(path).dirname.mkpath
        root.join(path).write(text)
      end
      checker = Checker.new(inventory: INVENTORY, gate: gate, root: root)
      result = checker.check
      assert_equal ["src/core/scholia-core.sty"], result.scanned
      assert_equal ["src/core/scholia-core.sty"], result.findings.map(&:path)

      root.join("src/stray.sty").write("")
      error = assert_raises(Error) { checker.check }
      assert_match(%r{does not assign: src/stray\.sty}, error.message)
    end
  end

  def units(*targets)
    TargetUnits.new(targets: targets)
  end

  def test_static_gate_fields_give_the_allowances
    core = Target.new("core-keys", "core", ["src/a.tex"],
                      { "declares-key-names" => true, "adapter-registry" => true,
                        "name-builders" => [{ "interface" => "\\x", "reason" => "builds x" }] })
    gate = Gate.load(inventory: units(core))
    assert_equal %w[core-keys], gate.key_name_declarers
    assert_equal %w[core-keys], gate.adapter_registries
    assert_equal [Allowance.new("core-keys", "\\x", "builds x")], gate.name_builders
    {
      { "outside-production" => ["tests/"] } => /unknown key\(s\): outside-production/,
      { "adapter-registry" => "yes" } => /adapter-registry must be true/,
      { "name-builders" => [{ "interface" => "\\x" }] } => /needs interface and reason/,
      { "name-builders" => "\\x" } => /name-builders must be a list/
    }.each do |fields, message|
      error = assert_raises(Error) { Gate.load(inventory: units(Target.new("core-keys", "core", ["src/a.tex"], fields))) }
      assert_match message, error.message
    end
    feature = Target.new("blocks-grammar", "features", ["src/b.sty"], { "declares-key-names" => true })
    error = assert_raises(Error) { Gate.load(inventory: units(feature)) }
    assert_match(/layer features/, error.message)
  end

  def test_skin_imports_read_the_skins_of_the_required_packages
    own = units(Target.new("paideia-article", "adapters", ["src/adapters/paideia-article.sty"], {}))
    required = units(Target.new("scholia-plain", "skins", ["src/skins/scholia-plain.sty"], {}))
    text = "\\RequirePackage{scholia-plain}"
    target = own.target("paideia-article")
    with = Scanner.new(gate: Gate.load(inventory: own, required: [required])).scan(text, target: target, path: "a.sty")
    without = Scanner.new(gate: Gate.load(inventory: own)).scan(text, target: target, path: "a.sty")
    assert_equal ["#{ADAPTERS}: Skin import"], with.findings.map(&:rule)
    assert_empty without.findings
  end

  def test_package_records_give_their_allowances
    root = ScholiaRecords::ROOT
    scholia = Gate.load(inventory: TargetUnits.load(root.join("scholia")))
    assert_equal %w[core-registry], scholia.adapter_registries
    assert_equal %w[core-keys core-skin-interface], scholia.key_name_declarers
    assert_equal %w[paideia-numbering], Gate.load(inventory: TargetUnits.load(root.join("paideia"))).name_builders.map(&:target)
  end

  FakeChecker = Struct.new(:result) do
    def check
      result
    end
  end

  def test_cli_reports_findings_and_fails
    finding = Finding.new("a.sty", 3, "#{CORE_AND_FEATURES}: Color use", "\\color")
    out = StringIO.new
    status = CLI.new(out: out, err: StringIO.new, checker: FakeChecker.new(Result.new(["a.sty"], [finding])))
                .run(%w[check --package scholia])
    assert_equal 1, status
    assert_equal "scholia/a.sty:3: core and features: Color use: \\color\n" \
                 "static boundary of scholia: 1 production file(s) scanned, 1 finding(s)\n", out.string
    clean = CLI.new(out: StringIO.new, err: StringIO.new, checker: FakeChecker.new(Result.new(["b.sty"], [])))
    assert_equal 0, clean.run(%w[check --package paideia --requires scholia])
    [[], ["check"], %w[check --package a --package b], %w[check --package a --tree b], %w[check --package]].each do |arguments|
      assert_equal 2, CLI.new(out: StringIO.new, err: StringIO.new).run(arguments), arguments.inspect
    end
    err = StringIO.new
    assert_equal 1, CLI.new(out: StringIO.new, err: err).run(%w[check --package nowhere])
    assert_includes err.string, "nowhere is not a package folder with tests/targets.yaml"
  end
end
