-- scholia/tests/cases.lua
-- The document cases of scholia, without a look.
-- The build file passes TREE, the search path of the check tree of the package:
-- the folder that l3build check fills with the package, its requirements and
-- the files of tests/support.

local TREE = ...

-- scholia-core rejects each malformed declaration and each unknown name, and
-- loads the adapter of the loaded class or the fallback. tests/support holds
-- the test package coreprobe, which declares one adapter of each kind.
local core_registry = [[
\usepackage{scholia-core}
\scholiaDeclareRegistry{role}{required={color}, optional={counter}}
\scholiaDeclareEntry{role}{warning}{color=red}
]]

local function core_error(file, preamble, expected)
  return {file = file, outcome = "error", preamble = core_registry .. preamble, expected = expected}
end

-- The key scheme: the test package coretest has the setup command \coresetup
-- and the component box. A case without an error checks the warning on the
-- engines that received a group but have no registered skin.
local core_keys = [[
\scholiaDeclareSetup{\coresetup}{coretest}
\scholiaDeclareComponent{coretest}{box}{kind=plain}
]]

-- The names of constructs: a component note holds the name of an environment
-- and of a command. Each code reports the name that the core appends.
local core_names = [[
\scholiaDeclareComponent{coretest}{note}{name=memo, mark name=memomark}
\newcommand\memodefine[2]{\newenvironment{#2}{\typeout{BEGIN=#1}}{}}
\newcommand\memomarkdefine[1]{\newcommand#1{\typeout{MARK=\string#1}}}
\scholiaDeclareName{coretest}{note/name}{environment}{memo environment}{\memodefine{memo}}
\scholiaDeclareName{coretest}{note/mark name}{command}{memo mark}{\memomarkdefine}
]]

local function core_key_error(file, preamble, body, expected)
  return {
    file = file,
    outcome = "error",
    preamble = core_registry .. core_keys .. preamble,
    body = body,
    expected = expected,
  }
end

local function core_engine_warning(file, preamble, body, expected, absent)
  return {
    file = file,
    outcome = "success",
    preamble = core_registry .. core_keys .. preamble,
    body = body,
    expected = expected,
    absent = absent,
  }
end

local function core_adapter(class, expected, absent)
  return {
    file = "core-adapter-" .. class .. ".tex",
    class = class,
    outcome = "success",
    preamble = "\\usepackage{coreprobe}",
    expected = "CoreProbe adapter: " .. expected,
    absent = "CoreProbe adapter: " .. absent,
  }
end

local function core_cases()
  return {
    name = "core-checks",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      core_error("core-unknown-registry.tex", [[\scholiaDeclareEntry{ghost}{a}{color=red}]],
        "The registry 'ghost' is not declared"),
      core_error("core-unknown-property.tex", [[\scholiaDeclareEntry{role}{a}{color=red, size=2}]],
        "declares no property 'size'"),
      core_error("core-missing-property.tex", [[\scholiaDeclareEntry{role}{a}{counter=x}]],
        "required property 'color'"),
      core_error("core-property-without-value.tex", [[\scholiaDeclareEntry{role}{a}{color}]],
        "registry 'role' needs a value"),
      core_error("core-property-repeated.tex", [[\scholiaDeclareEntry{role}{a}{color=red, color=blue}]],
        "property 'color' twice"),
      core_error("core-name-slash.tex", [[\scholiaDeclareEntry{role}{a/b}{color=red}]],
        "The entry name 'a/b' must be non-empty"),
      core_error("core-name-empty.tex", [[\scholiaDeclareEntry{role}{}{color=red}]],
        "The entry name '' must be non-empty"),
      core_error("core-registry-twice.tex", [[\scholiaDeclareRegistry{role}{required={icon}}]],
        "The registry 'role' is already declared"),
      core_error("core-property-twice.tex",
        [[\scholiaDeclareRegistry{other}{required={color}, optional={color}}]],
        "The property 'color' is listed twice"),
      core_error("core-registry-key.tex", [[\scholiaDeclareRegistry{other}{mandatory={color}}]],
        "The registry 'other' takes the keys required and"),
      core_error("core-reader-entry.tex", [[\edef\x{\scholiaEntryProperty{role}{ghost}{color}}]],
        "No entry 'ghost' in 'role'."),
      core_error("core-reader-property.tex", [[\edef\x{\scholiaEntryProperty{role}{warning}{size}}]],
        "No property 'size' in 'role'."),
      core_error("core-reader-registry.tex", [[\edef\x{\scholiaEntryProperty{ghost}{warning}{color}}]],
        "No registry 'ghost'."),
      core_error("core-map-registry.tex", [[\scholiaMapEntries{ghost}{\relax}]],
        "The registry 'ghost' is not declared"),
      core_error("core-adapter-outside.tex", [[\scholiaDeclareAdapter{article}{coreprobe-article}]],
        "\\scholiaDeclareAdapter must be used in the"),
      core_key_error("core-key-setup-component.tex", [[\coresetup{ghost/kind=x}]], nil,
        "The package 'coretest' declares no component"),
      core_key_error("core-key-instance-component.tex", "", [[\scholiaSetKeys{coretest}{ghost}{}]],
        "The package 'coretest' declares no component"),
      core_key_error("core-key-no-component.tex", [[\coresetup{kind=x}]], nil,
        "The key 'kind' of \\coresetup names no component"),
      core_key_error("core-key-component-alone.tex", [[\coresetup{box=x}]], nil,
        "The key 'box' of \\coresetup names a component"),
      core_key_error("core-key-setup-unknown.tex", [[\coresetup{box/size=2}]], nil,
        "takes no key 'size'."),
      core_key_error("core-key-instance-unknown.tex", "", [[\scholiaSetKeys{coretest}{box}{size=2}]],
        "takes no key 'size'."),
      core_key_error("core-key-path.tex", "", [[\scholiaSetKeys{coretest}{box}{kind/x=2}]],
        "takes no key 'kind/x'."),
      core_key_error("core-key-engine-depth.tex", "",
        [[\scholiaSetKeys{coretest}{box}{engine/a/b={x}}]],
        "The key 'engine/a/b' of the component 'box' must"),
      core_key_error("core-key-engine-name.tex", "", [[\scholiaSetKeys{coretest}{box}{engine={x}}]],
        "The key 'engine' of the component 'box' must"),
      core_key_error("core-key-choice.tex", "",
        [[\scholiaSetKeys{coretest}{box}{title align=middle}]],
        "The key 'title align' takes one of left, center,"),
      core_key_error("core-key-boolean.tex", [[\coresetup{box/breakable=yes}]], nil,
        "not 'yes'."),
      -- A declared key with the default true or false is boolean: alone it
      -- means true, and it takes no other value.
      {
        file = "core-key-declared-boolean.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. [[\scholiaDeclareComponent{coretest}{flag}{draft=false, size=2}]],
        body = [[{\scholiaSetKeys{coretest}{flag}{draft}\typeout{V1=\scholiaKeyValue{draft}}}]]
          .. [[{\scholiaSetKeys{coretest}{flag}{}\typeout{V2=\scholiaKeyValue{draft}}}]]
          .. [[{\scholiaSetKeys{coretest}{flag}{size}\typeout{V3=[\scholiaKeyValue{size}]}}]],
        expected = {"V1=true", "V2=false", "V3=[]"},
      },
      core_key_error("core-key-declared-boolean-value.tex",
        [[\scholiaDeclareComponent{coretest}{flag}{draft=false}]],
        [[\scholiaSetKeys{coretest}{flag}{draft=maybe}]],
        "The key 'draft' takes one of true, false"),
      -- A component of settings takes its declared keys, also one that bears the
      -- name of a portable key, and neither the portable keys nor an engine group.
      {
        file = "core-key-settings.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. [[\scholiaDeclareComponent*{coretest}{sizes}{length=2, width=3}]]
          .. [[\coresetup{sizes/width=4}]],
        body = [[{\scholiaSetKeys{coretest}{sizes}{}\typeout{V1=\scholiaKeyValue{length}\scholiaKeyValue{width}}}]],
        expected = "V1=24",
      },
      core_key_error("core-key-settings-portable.tex",
        [[\scholiaDeclareComponent*{coretest}{sizes}{length=2}\coresetup{sizes/color=red}]], nil,
        "takes no key 'color'."),
      core_key_error("core-key-settings-engine.tex",
        [[\scholiaDeclareComponent*{coretest}{sizes}{length=2}\coresetup{sizes/engine/tikz={draw}}]], nil,
        "takes no key 'engine/tikz'."),
      core_key_error("core-key-reserved.tex",
        [[\scholiaDeclareComponent{coretest}{note}{engine=x}]], nil,
        "'engine', which the core reserves."),
      core_key_error("core-key-twice.tex",
        [[\scholiaDeclareComponent{coretest}{note}{kind=a, kind=b}]], nil,
        "The component 'note' declares the key 'kind'"),
      core_key_error("core-component-twice.tex", [[\scholiaDeclareComponent{coretest}{box}{}]], nil,
        "The package 'coretest' already declares the"),
      core_key_error("core-setup-twice.tex", [[\scholiaDeclareSetup{\othersetup}{coretest}]], nil,
        "command \\coresetup."),
      core_key_error("core-key-reader.tex", [[\edef\x{\scholiaKeyValue{ghost}}]], nil,
        "No key 'ghost' here."),
      -- The reader of a setup value expands, follows the last setup, and reads a
      -- component from inside the instance of another one.
      {
        file = "core-key-setup-value.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. [[\scholiaDeclareComponent*{coretest}{sizes}{length=2}]],
        body = [[\edef\x{\scholiaSetupValue{coretest}{sizes}{length}}\typeout{V1=\x}]]
          .. [[\coresetup{sizes/length=5}{\scholiaSetKeys{coretest}{box}{}]]
          .. [[\typeout{V2=\scholiaSetupValue{coretest}{sizes}{length}}}]],
        expected = {"V1=2", "V2=5"},
      },
      -- TeX cuts the message of an expandable error at the width of an error line.
      core_key_error("core-key-setup-reader.tex", [[\edef\x{\scholiaSetupValue{coretest}{box}{ghost}}]], nil,
        "No setup key 'coretest/box/"),
      core_key_error("core-component-outside.tex", "", [[\scholiaDeclareComponent{coretest}{late}{}]],
        "Can be used only in preamble."),
      -- The core defines a declared name at the end of the preamble, after a
      -- setup may have renamed it. A taken name, an undeclared key, a wrong kind,
      -- a setup in the body and the key of one instance raise errors.
      {
        file = "core-name.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. core_names .. [[\coresetup{note/mark name=sketchmark}]],
        body = [[\begin{memo}\end{memo}\sketchmark\typeout{FREE=\ifdefined\memomark n\else y\fi}]],
        expected = {"BEGIN=memo", "MARK=\\sketchmark", "FREE=y"},
      },
      core_key_error("core-name-taken.tex", core_names .. [[\newenvironment{memo}{}{}]], nil,
        {"The name 'memo' of the memo environment is", "already taken. Rename it with the key",
          "note/name of the setup of 'coretest'."}),
      -- The end of an environment takes a name too, though not the name of a command.
      core_key_error("core-name-taken-end.tex", core_names .. [[\def\endmemo{}]], nil,
        "The name 'memo' of the memo environment is"),
      {
        file = "core-name-free-end.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. core_names .. [[\def\endmemomark{}]],
        body = [[\memomark]],
        expected = "MARK=\\memomark",
      },
      core_key_error("core-key-name-empty.tex", core_names .. [[\coresetup{note/name=}]], nil,
        {"The key note/name of the setup of 'coretest' is", "empty, but the memo environment needs a name."}),
      core_key_error("core-name-empty-command.tex", core_names .. [[\coresetup{note/mark name}]], nil,
        "The key note/mark name of the setup of"),
      core_key_error("core-name-key.tex",
        [[\scholiaDeclareName{coretest}{box/name}{environment}{box}{\relax}]], nil,
        "takes no key 'name'."),
      core_key_error("core-name-kind.tex",
        [[\scholiaDeclareName{coretest}{box/kind}{macro}{box}{\relax}]], nil,
        {"The name of the key box/kind is of kind", "environment or command, not 'macro'."}),
      core_key_error("core-name-late.tex", core_names, [[\coresetup{note/name=other}]],
        {"The key note/name belongs to the preamble: the", "name is defined at \\begin{document}."}),
      core_key_error("core-name-instance.tex", core_names,
        [[\scholiaSetKeys{coretest}{note}{name=other}]],
        {"The key 'name' does not apply to one instance.", "Set the key note/name of the setup of",
          "'coretest' in the preamble."}),
      core_engine_warning("core-engine-inactive.tex", "",
        [[\scholiaSetKeys{coretest}{box}{engine/ghost={x=1}}x]],
        "No skin is registered for the engines ghost,", nil),
      core_engine_warning("core-engine-noted.tex", "", [[\scholiaNoteEngineGroup{ghost}x]],
        "No skin is registered for the engines ghost,", nil),
      core_engine_warning("core-engine-none.tex", "", [[\scholiaSetKeys{coretest}{box}{kind=a}x]],
        "Output written on core-engine-none.pdf", "No skin is registered"),
      core_engine_warning("core-engine-active.tex",
        "\\ExplSyntaxOn\n\\__scholia_engine_activate:n { ghost }\n\\ExplSyntaxOff",
        [[\scholiaSetKeys{coretest}{box}{engine/ghost={x=1}}x]],
        "Output written on core-engine-active.pdf", "No skin is registered"),
      core_adapter("beamer", "beamer", "fallback"),
      core_adapter("report", "fallback", "article"),
      core_adapter("memoir", "fallback", "article"),
      core_adapter("scrartcl", "fallback", "article"),
    },
  }
end

-- The string lookup of scholia-core selects the table of the document
-- language. tests/support holds the test package stringprobe, whose English
-- and French tables live in files. A case without an error prints three
-- strings, or the information message of a fallback to English.
local string_show = [[\AtBeginDocument{\typeout{S=[\scholiaString{stringprobe}{hello}|]]
  .. [[\scholiaString{stringprobe}{question}]}}]]

local function string_case(file, preamble, expected, absent)
  return {
    file = file,
    outcome = "success",
    preamble = preamble .. "\n" .. string_show,
    expected = expected,
    absent = absent,
  }
end

local function string_error(file, preamble, body, expected)
  return {
    file = file,
    outcome = "error",
    preamble = "\\usepackage{stringprobe}\n" .. preamble,
    body = body,
    expected = expected,
  }
end

local function string_cases()
  return {
    name = "core-strings",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      string_case("strings-default.tex", [[\usepackage{stringprobe}]], "S=[Hello|Why?]",
        "Package scholia-core Info"),
      string_case("strings-french.tex", [[\usepackage[french]{babel}\usepackage{stringprobe}]],
        "S=[Bonjour|Pourquoi ?]", "Package scholia-core Info"),
      string_case("strings-before-babel.tex",
        [[\usepackage{stringprobe}\usepackage[french]{babel}]], "S=[Bonjour|Pourquoi ?]"),
      string_case("strings-british.tex", [[\usepackage[british]{babel}\usepackage{stringprobe}]],
        "S=[Hello|Why?]", "Package scholia-core Info"),
      string_case("strings-region.tex", [[\usepackage[french-ca]{babel}\usepackage{stringprobe}]],
        "S=[Bonjour|Pourquoi ?]"),
      string_case("strings-key.tex",
        [[\usepackage[english]{babel}\usepackage{stringprobe}\scholiasetup{strings/language=french}]],
        "S=[Bonjour|Pourquoi ?]"),
      string_case("strings-override.tex",
        [[\usepackage[french]{babel}\usepackage{stringprobe}\stringprobesetup{strings/hello=Salut}]],
        "S=[Salut|Pourquoi ?]"),
      string_case("strings-unknown.tex", [[\usepackage[ngerman]{babel}\usepackage{stringprobe}]],
        "No strings for the language 'ngerman', so the"),
      string_case("strings-partial.tex",
        [[\usepackage[ngerman]{babel}\usepackage{stringprobe}\scholiaDeclareLanguage{de}{ngerman}]]
          .. [[\scholiaDeclareStrings{stringprobe}{de}{hello=Hallo}]],
        "The language 'de' lacks stringprobe/question,"),
      string_case("strings-partial-value.tex",
        [[\usepackage[ngerman]{babel}\usepackage{stringprobe}\scholiaDeclareLanguage{de}{ngerman}]]
          .. [[\scholiaDeclareStrings{stringprobe}{de}{hello=Hallo}]],
        "S=[Hallo|Why?]"),
      string_error("string-unknown-override.tex", [[\stringprobesetup{strings/ghost=x}]], nil,
        "The package 'stringprobe' declares no string"),
      string_error("string-language-key.tex", [[\stringprobesetup{strings/language=fr}]], nil,
        "The key strings/language belongs to"),
      string_error("string-without-value.tex", [[\stringprobesetup{strings/hello}]], nil,
        "The string 'hello' needs a value."),
      string_error("string-component-alone.tex", [[\stringprobesetup{strings=x}]], nil,
        "The key 'strings' of \\stringprobesetup names a"),
      string_error("string-early.tex", [[\edef\x{\scholiaString{stringprobe}{hello}}]], nil,
        "String 'hello' before document."),
      string_error("string-language-late.tex", "", [[\scholiasetup{strings/language=french}]],
        "The key strings/language belongs to the"),
      -- The test of a string finds the English text of the fallback, and no
      -- text for an undeclared string.
      {file = "string-test.tex", outcome = "success", preamble = "\\usepackage{stringprobe}\n",
        body = [[\typeout{IF=\scholiaIfStringTF{stringprobe}{hello}{y}{n}\scholiaIfStringTF{stringprobe}{ghost}{y}{n}}]],
        expected = "IF=yn"},
      string_error("string-reader.tex", "", [[\edef\x{\scholiaString{stringprobe}{ghost}}]],
        "No string 'ghost' in"),
      string_error("string-reserved-component.tex",
        [[\scholiaDeclareComponent{stringprobe}{strings}{}]], nil,
        "component 'strings', which the core reserves."),
      string_error("string-named-language.tex",
        [[\scholiaDeclareStrings{stringprobe}{en}{language=x}]], nil,
        "No package declares a string 'language'"),
      string_error("string-no-english.tex", [[\scholiaDeclareStringFiles{ghostpkg}{ghost-strings}]],
        nil, "The package 'ghostpkg' has no English strings;"),
    },
  }
end

-- The skin interface resolves the skin of each instance and hands it the
-- record. tests/support holds the test package skinprobe, the minimal test
-- skin of the contract gate: the forms probebox and probetag, the plain skin
-- probe-plain and the skins probe-frame, probe-card and probe-chip. Each skin
-- writes RECORD=[skin|form|role|label|title|engine|breakable] to the log, and
-- each block skin writes END=<skin> at its end.
local skin_body = [[
\begin{probeblock}{tip}body\end{probeblock}
\begin{probeblock}{idea}body\end{probeblock}
\begin{probeblock}[skin=probe-card, breakable, engine/tikz={x=1}]{tip}%
\begin{probeblock}{idea}inner\end{probeblock}after\end{probeblock}
\probetag{idea} \probetag[engine/tcolorbox={arc=0pt}]{tip}]]

local skin_alpha = [[\scholiaDeclareTheme{alpha}{form/probebox=probe-frame, role/idea=probe-card}]]
local skin_beta = [[\scholiaDeclareTheme{beta}{form/probebox=probe-card, form/probetag=probe-chip}]]

-- An instance whose feature draws a second form inside the first one.
local skin_inner = [[
\NewDocumentCommand{\outerprobe}{O{}}{{\scholiaSetKeys{skinprobe}{box}{#1}%
\scholiaSkinBegin{probebox}{}\scholiaSkinUse{probetag}{label=inner}\scholiaSkinEnd{probebox}}}]]

local function skin_case(file, preamble, expected, absent)
  return {
    file = file,
    outcome = "success",
    preamble = "\\usepackage{skinprobe}\n" .. preamble,
    body = skin_body,
    expected = expected,
    absent = absent,
  }
end

local function skin_error(file, preamble, body, expected)
  return {
    file = file,
    outcome = "error",
    preamble = "\\usepackage{skinprobe}\n" .. preamble,
    body = body,
    expected = expected,
  }
end

local function skin_cases()
  return {
    name = "core-skins",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      skin_case("skin-key.tex", "", "RECORD=[probe-card|probebox|tip|Label tip|Ttip|x=1|true]",
        "No skin is registered"),
      skin_case("skin-plain.tex", "", "RECORD=[probe-plain|probetag|tip|tip|||]"),
      skin_case("skin-nested.tex", "", "END=card"),
      skin_case("skin-theme-form.tex", skin_alpha, "RECORD=[probe-frame|probebox|tip|"),
      skin_case("skin-theme-role.tex", skin_alpha, "RECORD=[probe-card|probebox|idea|"),
      skin_case("skin-role-without-form.tex", skin_alpha, "RECORD=[probe-plain|probetag|idea|"),
      -- A default skin of the setup that does not draw a form leaves that form
      -- to the theme, and the log names the pair; an unknown default skin
      -- still raises an error.
      skin_case("skin-default-without-form.tex", skin_beta .. [[\skinprobesetup{box/skin=probe-frame}]],
        {"RECORD=[probe-frame|probebox|tip|", "RECORD=[probe-chip|probetag|idea|",
          "The default skin 'probe-frame' does not"}),
      skin_error("skin-default-unknown.tex", [[\skinprobesetup{box/skin=ghost}]], [[\probetag{tip}]],
        "No skin 'ghost' is declared."),
      -- The instance draws the main form probebox, then the inner form probetag
      -- with the same keys. The skin of the instance does not implement the
      -- inner form, which takes the skin of the theme. The inner form takes the
      -- skin that implements it, and a skin that its own call gives must
      -- implement it. New keys open another instance, whose skin must
      -- implement its main form.
      {
        file = "skin-inner.tex",
        outcome = "success",
        preamble = "\\usepackage{skinprobe}\n" .. skin_beta .. skin_inner,
        body = [=[\outerprobe[skin=probe-frame]\outerprobe[skin=probe-plain]]=],
        expected = {"RECORD=[probe-frame|probebox|", "RECORD=[probe-chip|probetag|",
          "RECORD=[probe-plain|probetag|", "The skin 'probe-frame' of the instance"},
        absent = "Error",
      },
      skin_error("skin-inner-main.tex", skin_inner, [=[\outerprobe[skin=probe-chip]]=],
        "The skin 'probe-chip' does not implement the"),
      skin_error("skin-inner-call.tex", "",
        [[{\scholiaSetKeys{skinprobe}{box}{}\scholiaSkinUse{probetag}{}\scholiaSkinUse{probetag}{skin=probe-frame}}]],
        "The skin 'probe-frame' does not implement the"),
      skin_error("skin-inner-next.tex", "",
        [[\begin{probeblock}[skin=probe-frame]{tip}\probetag[skin=probe-frame]{tip}\end{probeblock}]],
        "The skin 'probe-frame' does not implement the"),
      skin_case("skin-next-theme.tex",
        skin_alpha .. skin_beta .. [[\scholiasetup{skins/theme={alpha, beta}}]],
        "RECORD=[probe-chip|probetag|idea|"),
      skin_case("skin-theme-order.tex",
        skin_alpha .. skin_beta .. [[\scholiasetup{skins/theme={beta, alpha}}]],
        "RECORD=[probe-card|probebox|tip|Label tip|Ttip||]", "probe-frame"),
      skin_case("skin-engine-group.tex", skin_beta, "RECORD=[probe-chip|probetag|tip|tip||arc=0pt|]"),
      -- A display form ends the paragraph in progress, so its code runs in vertical mode.
      {
        file = "skin-display.tex",
        outcome = "success",
        preamble = "\\usepackage{skinprobe}",
        body = "before \\probemark{idea} after",
        expected = {"MODE=v", "RECORD=[probe-plain|probemark|idea|idea|||]"},
        absent = "MODE=h",
      },
      -- A command form declared with box=false runs its code on the line in
      -- progress, outside a box; without the key, or with box=true, in a box.
      {
        file = "skin-unboxed.tex",
        outcome = "success",
        preamble = [[\usepackage{skinprobe}
\scholiaDeclareForm{probeline}{kind=command, box=false, plain=probe-plain}
\scholiaDeclareForm{probeinline}{kind=command, box=true, plain=probe-plain}
\scholiaDeclareSkinForm{probe-plain}{probeline}{code={\ifinner\typeout{LINE=y}\else\typeout{LINE=n}\fi}}
\scholiaDeclareSkinForm{probe-plain}{probeinline}{code={\ifinner\typeout{BOX=y}\else\typeout{BOX=n}\fi}}]],
        body = [[before \scholiaSkinUse{probeline}{} \scholiaSkinUse{probeinline}{} after]],
        expected = {"LINE=n", "BOX=y"},
        absent = "LINE=y",
      },
      skin_error("skin-form-box-kind.tex",
        [[\scholiaDeclareForm{f}{kind=display, box=false, plain=probe-plain}]], nil,
        "The key box of the form 'f' takes true or false,"),
      skin_error("skin-form-box-value.tex",
        [[\scholiaDeclareForm{f}{kind=command, box=no, plain=probe-plain}]], nil,
        "The key box of the form 'f' takes true or false,"),
      skin_error("skin-themes-without-order.tex", skin_alpha .. skin_beta, nil,
        "The document declares the themes alpha, beta;"),
      skin_error("skin-order-unknown.tex", skin_alpha .. [[\scholiasetup{skins/theme={alpha, ghost}}]],
        nil, "No theme 'ghost' is declared."),
      skin_error("skin-order-owner.tex", [[\skinprobesetup{skins/theme=alpha}]], nil,
        "The key skins/theme belongs to \\scholiasetup."),
      -- The core reads the order once, so a later setup of the key raises an error.
      skin_error("skin-order-late.tex", skin_alpha, [[\scholiasetup{skins/theme=alpha}]],
        {"The key skins/theme belongs to the preamble: the", "order of the themes is read at"}),
      skin_error("skin-skins-key.tex", [[\scholiasetup{skins/order=alpha}]], nil,
        "The key 'skins/order' is unknown;"),
      skin_error("skin-reserved-component.tex", [[\scholiaDeclareComponent{skinprobe}{skins}{}]], nil,
        "component 'skins', which the core reserves."),
      skin_error("skin-form-twice.tex",
        [[\scholiaDeclareForm{probebox}{kind=command, plain=probe-plain}]], nil,
        "The form 'probebox' is already declared."),
      skin_error("skin-form-key.tex", [[\scholiaDeclareForm{f}{kind=command, plain=probe-plain, size=2}]],
        nil, "The form 'f' takes the keys kind, fields, plain"),
      skin_error("skin-form-kind.tex", [[\scholiaDeclareForm{f}{kind=box, plain=probe-plain}]], nil,
        "The kind of the form 'f' is environment, command"),
      skin_error("skin-form-plain.tex", [[\scholiaDeclareForm{f}{kind=command}]], nil,
        "The form 'f' needs a plain skin:"),
      skin_error("skin-field-portable.tex",
        [[\scholiaDeclareForm{f}{kind=command, fields={color}, plain=probe-plain}]], nil,
        "The form 'f' cannot declare the field 'color',"),
      skin_error("skin-field-core.tex",
        [[\scholiaDeclareForm{f}{kind=command, fields={role}, plain=probe-plain}]], nil,
        "The form 'f' cannot declare the field 'role',"),
      skin_error("skin-twice.tex", [[\scholiaDeclareSkin{probe-card}{tikz}]], nil,
        "The skin 'probe-card' is already declared."),
      skin_error("skin-part-key.tex", [[\scholiaDeclareSkinForm{probe-card}{probetag}{draw={x}}]], nil,
        "begin, end and code, not 'draw'."),
      skin_error("skin-undeclared.tex", [[\scholiaDeclareSkinForm{ghost}{probetag}{code={x}}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-theme-twice.tex", [[\scholiaDeclareTheme{a}{}\scholiaDeclareTheme{a}{}]], nil,
        "The theme 'a' is already declared."),
      -- A theme extended after its declaration assigns the added skin; without
      -- the extension, the tag of the role idea takes the plain skin.
      skin_case("skin-theme-extend.tex",
        skin_alpha .. [[\scholiaExtendTheme{alpha}{form/probetag=probe-chip}]],
        "RECORD=[probe-chip|probetag|idea|"),
      skin_error("skin-theme-extend-unknown.tex", [[\scholiaExtendTheme{ghost}{form/probetag=probe-chip}]],
        nil, "No theme 'ghost' is declared."),
      skin_error("skin-theme-key.tex", [[\scholiaDeclareTheme{a}{probebox=probe-card}]], nil,
        "The theme 'a' takes keys form/<form> and"),
      skin_error("skin-plain-unknown.tex", [[\scholiaDeclareForm{f}{kind=command, plain=ghost}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-plain-without-form.tex",
        [[\scholiaDeclareForm{f}{kind=command, plain=probe-card}]], nil,
        "The skin 'probe-card' does not implement the"),
      skin_error("skin-parts.tex", [[\scholiaDeclareSkinForm{probe-chip}{probebox}{code={x}}]], nil,
        "The skin 'probe-chip' draws the environment form"),
      skin_error("skin-parts-display.tex", [[\scholiaDeclareSkinForm{probe-chip}{probemark}{begin={x}}]], nil,
        "The skin 'probe-chip' draws the display form"),
      skin_error("skin-part-form.tex", [[\scholiaDeclareSkinForm{probe-chip}{ghost}{code={x}}]], nil,
        "No form 'ghost' is declared."),
      skin_error("skin-theme-form-unknown.tex", [[\scholiaDeclareTheme{a}{form/ghost=probe-card}]], nil,
        "No form 'ghost' is declared."),
      skin_error("skin-theme-skin.tex", [[\scholiaDeclareTheme{a}{form/probebox=ghost}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-theme-skin-form.tex", [[\scholiaDeclareTheme{a}{form/probebox=probe-chip}]], nil,
        "The skin 'probe-chip' does not implement the"),
      skin_error("skin-theme-role-unknown.tex", [[\scholiaDeclareTheme{a}{role/idea=ghost}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-call-form.tex", "", [[\scholiaSkinUse{ghost}{}]], "No form 'ghost' is declared."),
      skin_error("skin-call-environment.tex", "", [[\scholiaSkinUse{probebox}{}]],
        "The form 'probebox' is of kind environment; call"),
      skin_error("skin-call-command.tex", "", [[\scholiaSkinBegin{probetag}{}]],
        "The form 'probetag' is of kind command; call"),
      skin_error("skin-call-display.tex", "", [[\scholiaSkinBegin{probemark}{}]],
        "The form 'probemark' is of kind display; call"),
      skin_error("skin-call-field.tex", "", [[\scholiaSkinUse{probetag}{size=2}]],
        "The form 'probetag' has no field 'size'."),
      skin_error("skin-call-bare.tex", "", [[\scholiaSkinUse{probetag}{label}]],
        "The field 'label' needs a value."),
      skin_error("skin-call-skin.tex", "", [[\begin{probeblock}[skin=ghost]{tip}x\end{probeblock}]],
        "No skin 'ghost' is declared."),
      skin_error("skin-call-skin-form.tex", "",
        [[\begin{probeblock}[skin=probe-chip]{tip}x\end{probeblock}]],
        "The skin 'probe-chip' does not implement the"),
      skin_error("skin-call-end.tex", "", [[\scholiaSkinEnd{probebox}]],
        "\\scholiaSkinEnd{probebox} closes no instance of"),
      skin_error("skin-reader.tex", "", [[\edef\x{\scholiaField{ghost}}]], "No field 'ghost' here."),
    },
  }
end

-- The block grammar with its plain skins. The check tree of scholia holds no
-- file of semeia: a role names its icon, and loads nothing.
local blocks_load = [[\usepackage{scholia-blocks,scholia-plain}]]

local function blocks_case(file, preamble, body, text, expected)
  return {
    file = file,
    outcome = "success",
    preamble = (preamble or blocks_load),
    body = body,
    text = text,
    expected = expected,
    absent = "Warning:",
  }
end

local function blocks_error(file, preamble, body, expected)
  return {file = file, outcome = "error", preamble = preamble, body = body, expected = expected}
end

local function blocks_cases()
  return {
    name = "blocks",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      -- Each form prints its label, then its number, its provisional mark and
      -- its title; the mark stands in a paragraph of its own, and the badge
      -- omits the title.
      blocks_case("blocks-plain.tex", nil,
        [[\begin{tipbox}[title=First tip]Body of the tip.\end{tipbox}
\begin{warningbox}Untitled warning.\end{warningbox}
Before \tipmark[title=A mark] after. Inline \questiontag[title=why] and \remarktag.
\begin{tipbox}[provisional, number=7]Seven.\end{tipbox}
\begin{tipbox}[provisional, title=T]Eight.\end{tipbox}
\begin{tipbox}[title row=false]Bare.\end{tipbox}
Numbered \tiptag[number=3].
Badges: \tipbadge, \warningbadge[provisional, title=T] and \tipbadge[number=5].]],
        {"Tip (First tip). Body of the tip.", "Warning. Untitled warning.", "Before Tip (A mark) after.",
          "[Question (why)] and [Remark].", "Tip 7 Provisional", "Tip Provisional (T). Eight. Bare.",
          "Numbered [Tip 3].", "Badges: Tip, Warning Provisional and Tip 5."}),
      blocks_case("blocks-french.tex", [[\usepackage[T1]{fontenc}\usepackage[french]{babel}]] .. blocks_load,
        [[\begin{tipbox}x\end{tipbox}\questiontag]], {"Astuce. x", "[Question]"}),
      -- A role with a counter steps it at each instance, unless the call
      -- gives the number.
      blocks_case("blocks-counter.tex",
        blocks_load .. [[\newcounter{claimctr}\scholiaDeclareRole{scholia}{claim}{icon=pin, counter=claimctr}]]
          .. [[\scholiaDeclareStrings{scholia}{en}{claim=Claim}]],
        [[\begin{claimbox}a\end{claimbox}\begin{claimbox}[number=X]b\end{claimbox}
\begin{claimbox}c\end{claimbox}\claimtag]],
        {"Claim 1. a", "Claim X. b", "Claim 2. c", "[Claim 3]"}),
      -- A role declares further keys of its component and a command that
      -- prepares each instance; the fields that the command gives replace the
      -- empty extras, which the plain heading prints after the title.
      blocks_case("blocks-prepare.tex",
        blocks_load .. [[\newcommand\claimprepare{\scholiaBlockFields{extras={[\scholiaKeyValue{stance}]}}}]]
          .. [[\scholiaDeclareRole{scholia}{claim}{icon=pin, keys={stance=open}, prepare=\claimprepare}]]
          .. [[\scholiaDeclareStrings{scholia}{en}{claim=Claim}]],
        [=[\begin{claimbox}[title=T]a\end{claimbox}\begin{claimbox}[stance=firm]b\end{claimbox}
\claimtag[stance=weak]]=],
        {"Claim (T) [open]. a", "Claim [firm]. b", "[Claim [weak]]"}),
      blocks_case("blocks-rename.tex",
        blocks_load .. [[\scholiasetup{tip/block name=astuce, tip/tag name=astucetag, tip/badge name=astucebadge}]],
        [[\begin{astuce}r\end{astuce}\astucetag\astucebadge
\typeout{TIPBOX=\ifdefined\tipbox defined\else free\fi}]],
        {"Tip. r", "[Tip]Tip"}, "TIPBOX=free"),
      -- A consumer changes a body through its hooks, or redefines it once
      -- the document begins.
      blocks_case("blocks-hooks.tex",
        blocks_load .. [[\AddToHook{env/tipbox/begin}{\typeout{HOOK=begin}}]]
          .. [[\AtBeginDocument{\renewenvironment{remarkbox}{\typeout{RENEW=remark}}{}}]],
        [[\begin{tipbox}h\end{tipbox}\begin{remarkbox}z\end{remarkbox}]],
        nil, {"HOOK=begin", "RENEW=remark"}),
      blocks_case("blocks-verbatim.tex", nil,
        [[\begin{tipbox}[title=Code]\verb|a_b%c| and
\begin{verbatim}
x_{1} % y
\end{verbatim}
\end{tipbox}]],
        {"Tip (Code). a_b%c and", "x_{1} % y"}),
      blocks_error("blocks-renew-preamble.tex", blocks_load .. [[\renewenvironment{tipbox}{}{}]], nil,
        "Environment tipbox undefined"),
      blocks_error("blocks-name-before.tex", [[\newenvironment{tipbox}{}{}]] .. blocks_load, nil,
        "The name 'tipbox' of the block form of the"),
      blocks_error("blocks-name-after.tex", blocks_load .. [[\newcommand\tipmark{}]], nil,
        "The name 'tipmark' of the mark form of"),
      blocks_error("blocks-name-badge.tex", blocks_load .. [[\newcommand\tipbadge{}]], nil,
        "The name 'tipbadge' of the badge form of"),
      blocks_error("blocks-name-renamed.tex", blocks_load .. [[\scholiasetup{tip/tag name=center}]], nil,
        "The name 'center' of the tag form of"),
      -- A name belongs to the preamble and to the document: a setup in the body
      -- and the key of one instance raise errors.
      blocks_error("blocks-name-late.tex", blocks_load, [[\scholiasetup{tip/block name=astuce}]],
        {"The key tip/block name belongs to the preamble:", "the name is defined at \\begin{document}."}),
      blocks_error("blocks-name-instance.tex", blocks_load, [[\begin{tipbox}[block name=astuce]x\end{tipbox}]],
        {"The key 'block name' does not apply to one", "instance. Set the key tip/block name of the"}),
      blocks_error("blocks-role-key.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{claim}{icon=pin, colour=red}]],
        nil, "The role 'claim' takes the keys icon,"),
      blocks_error("blocks-role-icon.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{claim}{label=claim}]],
        nil, "The role 'claim' needs an icon"),
      blocks_error("blocks-role-label.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{claim}{icon=pin}]],
        nil, "The role 'claim' has no English label."),
      blocks_error("blocks-role-exists.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{tip}{icon=pin}]],
        nil, "The role 'tip' is already declared."),
      blocks_error("blocks-call-key.tex", blocks_load, [[\begin{tipbox}[colour=red]x\end{tipbox}]],
        "The component 'tip' of the package 'scholia'"),
    },
  }
end

-- The sequences with their plain skin. A probe skin of the engine tikz prints
-- the form, the current stage, the engine group and the state of each stage, so
-- that the order of the keys and the readers show in the text. The probe also
-- registers the engine of the groups of the shared stages and links, so that
-- the core does not warn about them.
local sequence_probe = [[\scholiaDeclareSkin{probe}{tikz}
\newcommand\probestate[1]{#1=\scholiaStageState{#1};}
\scholiaDeclareSkinForm{probe}{sequence list}{code={L:\scholiaField{current}:\scholiaField{engine}:%
\scholiaMapStages{\scholiaField{sequence}}{\probestate}}}
\scholiaDeclareSkinForm{probe}{sequence diagram}{code={D:\scholiaField{current}:\scholiaField{engine}:%
\scholiaMapStages{\scholiaField{sequence}}{\probestate}}}
]]
local sequence_load = [[\usepackage{scholia-sequence}
\scholiaDeclareSequence{talk}{form=diagram}
\scholiaDeclareStage{talk}{1}{title=Model, subtitle=Micro\\dynamics, engine/tikz={at=0}}
\scholiaDeclareStage{talk}{2}{title=Second}
\scholiaDeclareLink{talk}{1}{2}{engine/tikz={bend}}
]] .. sequence_probe

local function sequence_case(file, preamble, body, text, expected)
  return {
    file = file,
    outcome = "success",
    preamble = sequence_load .. (preamble or ""),
    body = body,
    text = text,
    expected = expected,
    absent = "Warning:",
  }
end

local function sequence_engine_warning(file, preamble, expected)
  return {file = file, outcome = "success", preamble = sequence_load .. preamble, body = "x",
    expected = expected}
end

local function sequence_error(file, preamble, body, expected)
  return {file = file, outcome = "error", preamble = sequence_load .. (preamble or ""), body = body,
    expected = expected}
end

local function sequence_cases()
  return {
    name = "sequence",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      -- The plain skin numbers the stages and sets a subtitle in parentheses,
      -- with its line break as a space; a stage declared again keeps its place.
      sequence_case("sequence-plain.tex",
        [[\scholiaDeclareStage{talk}{1}{title=Model again}]],
        [[\scholiasequence[current=2]{talk}
\scholiaDeclareSequence{course}{}\scholiaDeclareStage{course}{s}{title=Session}
\scholiasequence{course}]],
        {"1. Model again 2. Second", "1. Session"}),
      -- The setup, then the sequence, then the drawing set the keys, and the
      -- engine groups join in that order.
      sequence_case("sequence-keys.tex",
        [[\scholiasetup{sequence/form=list, sequence/skin=probe, sequence/engine/tikz={s}}
\scholiaDeclareSequence{deck}{form=diagram, engine/tikz={a}}
\scholiaDeclareStage{deck}{1}{title=One}\scholiaDeclareStage{deck}{2}{title=Two}]],
        [[\scholiasequence[current=1]{deck}
\scholiasequence[form=list, engine/tikz={b}]{deck}]],
        {"D:1:s,a:1=current;2=upcoming;", "L::s,a,b:1=neutral;2=neutral;"}),
      -- The number of a stage against that of the current stage gives its
      -- state, whatever the order of the names.
      sequence_case("sequence-states.tex",
        [[\scholiasetup{sequence/skin=probe}
\scholiaDeclareSequence{plan}{form=list}
\scholiaDeclareStage{plan}{c}{title=C}\scholiaDeclareStage{plan}{a}{title=A}%
\scholiaDeclareStage{plan}{b}{title=B}]],
        [[\scholiasequence[current=a]{plan}\scholiasequence[current=c]{plan}%
\scholiasequence[current=b]{plan}]],
        {"L:a::c=past;a=current;b=upcoming;", "L:c::c=current;a=upcoming;b=upcoming;",
          "L:b::c=past;a=past;b=current;"}),
      -- The readers give each property, and an absent optional one is empty.
      sequence_case("sequence-readers.tex", nil,
        [[(\scholiaStageProperty{talk}{2}{number})(\scholiaStageProperty{talk}{1}{engine/tikz})%
(\scholiaStageProperty{talk}{2}{subtitle})(\scholiaLinkProperty{talk}{1}{to})%
(\scholiaLinkProperty{talk}{1}{engine/tikz})(\scholiaStageState{1})
\newcommand\link[1]{[#1:\scholiaLinkProperty{talk}{#1}{from}]}\scholiaMapLinks{talk}{\link}]],
        {"(2)(at=0)()(2)(bend)(neutral)", "[1:1]"}),
      -- The core warns about the engine of a group of a stage or of a link when
      -- no skin of that engine is registered.
      sequence_engine_warning("sequence-engine-stage.tex",
        [[\scholiaDeclareStage{talk}{3}{title=Third, engine/ghost={at=1}}]],
        "No skin is registered for the engines ghost,"),
      sequence_engine_warning("sequence-engine-link.tex",
        [[\scholiaDeclareLink{talk}{2}{1}{engine/ghost={bend}}]],
        "No skin is registered for the engines ghost,"),
      sequence_error("sequence-unknown.tex", nil, [[\scholiasequence{other}]],
        "No sequence 'other' is declared"),
      sequence_error("sequence-exists.tex", [[\scholiaDeclareSequence{talk}{}]], nil,
        "The sequence 'talk' is already declared."),
      sequence_error("sequence-slash.tex", [[\scholiaDeclareStage{talk}{a/b}{title=x}]], nil,
        "The name of a stage must be non-empty and"),
      sequence_error("sequence-stage-key.tex", [[\scholiaDeclareStage{talk}{3}{title=x, colour=red}]], nil,
        "The stage '3' takes the keys title,"),
      sequence_error("sequence-stage-title.tex", [[\scholiaDeclareStage{talk}{3}{subtitle=x}]], nil,
        "The stage '3' needs a title"),
      sequence_error("sequence-link-key.tex", [[\scholiaDeclareLink{talk}{1}{2}{bend=left}]], nil,
        "A link of the sequence 'talk' takes only"),
      sequence_error("sequence-form-declared.tex", [[\scholiaDeclareSequence{other}{form=table}]], nil,
        "The key form takes list or diagram, not"),
      sequence_error("sequence-form-drawn.tex", nil, [[\scholiasequence[form=table]{talk}]],
        "The key form takes list or diagram, not"),
      sequence_error("sequence-current.tex", nil, [[\scholiasequence[current=9]{talk}]],
        "The sequence 'talk' has no stage '9'."),
      sequence_error("sequence-link-end.tex", [[\scholiaDeclareLink{talk}{2}{7}{}]],
        [[\scholiasequence{talk}]], "The sequence 'talk' has no stage '7'."),
      sequence_error("sequence-reader-stage.tex", nil, [[\scholiaStageProperty{talk}{9}{title}]],
        "No stage '9'."),
      sequence_error("sequence-reader-property.tex", nil, [[\scholiaStageProperty{talk}{1}{colour}]],
        "No property 'colour'."),
    },
  }
end

-- The entry point scholia draws a block without a look, and rejects an option,
-- because the packages read the language and the class from the document. The
-- package scholia-math works alone.
local function entry_cases()
  return {
    name = "entry",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      {file = "entry-plain.tex", outcome = "success", preamble = "\\usepackage{scholia}\n",
        body = "\\begin{tipbox}[title=Units]Body.\\end{tipbox}", text = "Tip (Units). Body.",
        absent = {"Warning:", "tcolorbox.sty", "tikz.sty", "graphicx.sty"}},
      {file = "entry-option.tex", outcome = "error", preamble = "\\usepackage[french]{scholia}\n",
        expected = "Unknown option"},
      {file = "entry-math.tex", outcome = "success", preamble = "\\usepackage{scholia-math}\n",
        body = "\\begin{theorembox}[title=Units]Body.\\end{theorembox}", text = "Theorem (Units). Body.",
        absent = {"Warning:", "tcolorbox.sty", "tikz.sty", "graphicx.sty"}},
    },
  }
end

return {
  groups = {core_cases(), string_cases(), skin_cases(), blocks_cases(), sequence_cases(), entry_cases()},
}
