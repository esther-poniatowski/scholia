-- scholia/scripts/rewrite-data.lua
-- The data file of the rewrite script: each former interface of the single
-- package scholia of commit 8128c09, with its target, its reason and, for a
-- row coded rewrite, the kind of its rule and, once written, the templates of
-- its rewrite in the field rewrite, which rewrite/rules.lua describes. A row
-- whose commands no package of the release defines lists them in the field
-- undefined, with the step of the migration guide that replaces them. The
-- sections forms and icons hold the former roles and icon files that the rules
-- read. The generator rewrite-tables writes
-- from this file the tables of docs/internals/public-surface-inventory.md and
-- the rename tables of step 2 of docs/guide/migration.md; edit this file, not
-- those tables. Each text is Markdown, as the documents print it.
return {
  -- The tables of the inventory, in the order of the document.
  inventory = {
    {
      id = [[blocks-of-scholia]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`warningbox`, `tipbox`, `methodbox`, `remarkbox`, `questionbox`, `objectivebox`, `errorbox`, `instructionbox`]],
          definition = [[`callouts/scholia-callouts-types.sty:51-61`]],
          target = [[the same names, produced as `<role>box` by the declarations of the neutral roles of `scholia`]],
          reason = [[`generated`]],
        },
        {
          former = [[`\warningmark`, `\tipmark`, `\methodmark`, `\remarkmark`, `\questionmark`, `\objectivemark`, `\errormark`, `\instructionmark`]],
          definition = [[`callouts/scholia-callouts-types.sty:51-61`]],
          target = [[the same names, produced as `<role>mark`]],
          reason = [[`generated`]],
        },
        {
          former = [[`definitionbox`, `notationbox`, `theorembox`, `\definitionmark`, `\notationmark`, `\theoremmark`]],
          definition = [[`callouts/scholia-callouts-types.sty:51-61`]],
          target = [[the same names, produced by the declarations of `scholia-math`]],
          reason = [[`generated`]],
        },
        {
          former = [[`summarybox`, `\summarymark`]],
          definition = [[`callouts/scholia-callouts-types.sty:73-101`]],
          target = [[produced for the role `summary`; `scholia-classic` assigns to the role the skin that reproduces its dotted frame]],
          reason = [[`generated`]],
        },
        {
          former = [[`proofbox`, `\proofmark`]],
          definition = [[`callouts/scholia-callouts-types.sty:114-158`]],
          target = [[produced for the role `proof` of `scholia-math`; `scholia-classic` assigns the attached-title skin to the role]],
          reason = [[`generated`]],
        },
        {
          former = [[`exampleillustration`]],
          definition = [[`callouts/scholia-callouts-types.sty:188-206`]],
          target = [[`examplebox` of a role `example`, to which `scholia-classic` assigns the caption skin]],
          reason = [[`rewrite` (25)]],
          rule = [[rename]],
          rewrite = {
            {environment = "exampleillustration", spec = "o", to = "examplebox", keys = {"@tcolorbox:#1"}},
          },
        },
        {
          former = [[`methodconcise`]],
          definition = [[`callouts/scholia-callouts-types.sty:106-108`]],
          target = [[`methodbox` with the portable key `title row=false`, which omits the title row]],
          reason = [[`rewrite` (45)]],
          rule = [[rename-keys]],
          rewrite = {
            {environment = "methodconcise", spec = "o", to = "methodbox", keys = {"title row=false", "@tcolorbox:#1"}},
          },
        },
        {
          former = [[`ideacard`]],
          definition = [[`cards/scholia-cards-types.sty:27`]],
          target = [[`ideabox` of a role `idea`, to which `scholia-classic` assigns the card skin]],
          reason = [[`rewrite` (11)]],
          rule = [[rename]],
          rewrite = {
            {environment = "ideacard", spec = "o", to = "ideabox", keys = {"@card:#1"}},
          },
        },
      },
    },
    {
      id = [[resource-types-and-labels]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`\notionlabel`, `\exerciselabel`, `\solutionlabel`, `\methodlabel`, `\assessmentlabel`, `\autochecklabel`, `\keypointlabel`, `\researchlabel`, `\summarylabel`, `\diagnosticlabel`, with their starred forms]],
          definition = [[`labels/scholia-labels.sty:35-44`]],
          target = [[`\paideiaresource{<type>}`, the tag form of the resource type of the same name, such as `\paideiaresource{knowledge}` for `\notionlabel` and `\paideiaresource{selfcheck}` for `\autochecklabel`; a starred form becomes the key `arrow`]],
          reason = [[`rewrite` (43, in five of the ten names)]],
          rule = [[arguments]],
          rewrite = {
            {command = "notionlabel", spec = "s m", handler = "label", type = "knowledge"},
            {command = "exerciselabel", spec = "s m", handler = "label", type = "exercise"},
            {command = "solutionlabel", spec = "s m", handler = "label", type = "solution"},
            {command = "methodlabel", spec = "s m", handler = "label", type = "method"},
            {command = "assessmentlabel", spec = "s m", handler = "label", type = "assessment"},
            {command = "autochecklabel", spec = "s m", handler = "label", type = "selfcheck"},
            {command = "keypointlabel", spec = "s m", handler = "label", type = "keypoint"},
            {command = "researchlabel", spec = "s m", handler = "label", type = "research"},
            {command = "summarylabel", spec = "s m", handler = "label", type = "summary"},
            {command = "diagnosticlabel", spec = "s m", handler = "label", type = "diagnostic"},
          },
        },
        {
          former = [[the type key `notion`, as an argument of `\newTypedPage`, `indexTypeTable` and `\summaryRef`]],
          definition = [[`typedpages/scholia-typedpages-types.sty:52-62`]],
          target = [[the type `knowledge` of `paideia-defaults`]],
          reason = [[`rewrite`]],
          rule = [[rename]],
        },
        {
          former = [[the type key `autocheck`, as an argument of `\newTypedPage`, `indexTypeTable` and `\summaryRef`]],
          definition = [[`typedpages/scholia-typedpages-types.sty:52-62`]],
          target = [[the type `selfcheck` of `paideia-defaults`]],
          reason = [[`rewrite`]],
          rule = [[rename]],
        },
        {
          former = [[`\summaryRef`]],
          definition = [[`summary/scholia-summary.sty:137-140`]],
          target = [[`\paideiaresource{<type>}` with the keys `number` and `title`]],
          reason = [[`rewrite` (23)]],
          rule = [[arguments]],
          rewrite = {
            {command = "summaryRef", spec = "m m o", output = "\\paideiaresource#keys{#1}", keys = {"number=#2", "title={#3}"}, arg_values = {[1] = "types"}},
          },
        },
      },
    },
    {
      id = [[typed-pages]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`\newTypedPage`]],
          definition = [[`typedpages/scholia-typedpages-framework.sty:233-245`]],
          target = [[`paideia`: the environment `typedpage` with the keys `type`, `reference`, `chapter` and `title`; the rewrite closes each page before the next page or the end of the document]],
          reason = [[`rewrite` (179)]],
          rule = [[region]],
          rewrite = {
            {command = "newTypedPage", spec = "m m m m", handler = "typed-page"},
          },
        },
        {
          former = [[`summarypage`, `keypointpage`]],
          definition = [[`typedpages/scholia-typedpages-types.sty:85-109`]],
          target = [[`paideia`: the environment `typedpage` with the keys `type` and `frame`; `summarypage` also sets `headings=false` to omit its header and footer, and `keypointpage` sets `rules=false` to keep its header and footer without rules]],
          reason = [[`rewrite` (39, 30)]],
          rule = [[region]],
          rewrite = {
            {environment = "summarypage", spec = "m m m", to = "typedpage", keys = {"type=summary", "reference=#1", "chapter={#2}", "title={#3}", "frame", "headings=false"}},
            {environment = "keypointpage", spec = "m m m", to = "typedpage", keys = {"type=keypoint", "reference=#1", "chapter={#2}", "title={#3}", "frame", "rules=false"}},
          },
        },
        {
          former = [[`\Author`, `\Year`]],
          definition = [[`typedpages/scholia-typedpages-framework.sty:32-33`]],
          target = [[`paideia`: the keys `typedpage/author` and `typedpage/year` of `\paideiasetup`, which the footer reads]],
          reason = [[`rewrite` (261, 258)]],
          rule = [[setup]],
          rewrite = {
            {command = "renewcommand", spec = "s m o o m", handler = "definition", names = {Author = "typedpage/author", Year = "typedpage/year"}},
          },
        },
      },
    },
    {
      id = [[exercises]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`exauto`]],
          definition = [[`exercises/scholia-exercises.sty:198-211`]],
          target = [[`exercisebox`, the block of the `paideia` role `exercise`; the default kind is `autonomous`, and the second optional argument becomes the key `level`]],
          reason = [[`rewrite` (442)]],
          rule = [[arguments]],
          rewrite = {
            {environment = "exauto", spec = "o o", to = "exercisebox", keys = {"title={#1}", "level=#2"}},
          },
        },
        {
          former = [[`exguided`, `exsemiguided`, `exmodel`]],
          definition = [[`exercises/scholia-exercises.sty:150-233`]],
          target = [[`exercisebox` with `kind=guided`, `kind=semiguided` or `kind=modeling`]],
          reason = [[`rewrite` (10, 2, 8)]],
          rule = [[rename-keys]],
          rewrite = {
            {environment = "exguided", spec = "o", to = "exercisebox", keys = {"title={#1}", "kind=guided"}},
            {environment = "exsemiguided", spec = "o", to = "exercisebox", keys = {"title={#1}", "kind=semiguided"}},
            {environment = "exmodel", spec = "o", to = "exercisebox", keys = {"title={#1}", "kind=modeling"}},
          },
        },
        {
          former = [[`excorrection`]],
          definition = [[`exercises/scholia-exercises.sty:344-363`]],
          target = [[`solutionbox`, the block of the `paideia` role `solution`, which takes the label and the counter of the exercise; the title argument becomes the key `title`, and the optional number the key `number`]],
          reason = [[`rewrite` (74)]],
          rule = [[arguments]],
          rewrite = {
            {environment = "excorrection", spec = "o m", to = "solutionbox", keys = {"number=#1", "title={#2}"}},
          },
        },
        {
          former = [[`extwocol`]],
          definition = [[`exercises/scholia-exercises.sty:285-299`]],
          target = [[`paideia`: the column layout `incolumns`, which sets any content in columns, with the keys `columns`, 2 by default, and `rule`; the argument `[separator]` becomes the key `rule`]],
          reason = [[`rewrite` (66)]],
          rule = [[arguments]],
          rewrite = {
            {environment = "extwocol", spec = "o", to = "incolumns", keys = {"rule@if#1"}},
          },
        },
        {
          former = [[`\methodHint`, `\approachHint`]],
          definition = [[`callouts/scholia-callouts-types.sty:222-253`]],
          target = [[the mark form with the skin `classic-run-in` of `scholia-classic`, which draws a labelled tag followed by text in the role colour; `\methodHint{<text>}` becomes `\methodmark[skin=classic-run-in, title={<text>}]`; `\approachHint{<text>}` and its starred form become `\approachmark[title={<text>}]` of the `paideia` role `approach`, to which `scholia-classic` assigns the skin `classic-run-in`, numbered by the counter `paideia-approach`, which restarts at each exercise, each solution and each question item]],
          reason = [[`rewrite` (131, 10)]],
          rule = [[arguments]],
          rewrite = {
            {command = "methodHint", spec = "m", output = "\\methodmark#keys", keys = {"skin=classic-run-in", "title={#1}"}},
            {command = "approachHint", spec = "s m", output = "\\approachmark#keys", keys = {"title={#2}"}},
          },
        },
        {
          former = [[`\qstatement`]],
          definition = [[`exercises/scholia-exercises.sty:375-384`]],
          target = [[`paideia`: the key `statement` of the item `question`]],
          reason = [[`rewrite` (225)]],
          rule = [[content]],
          rewrite = {
            {command = "qstatement", spec = "m", output = "\\question#keys", keys = {"statement={#1}"}},
          },
        },
        {
          former = [[`hint`]],
          definition = [[`exercises/scholia-exercises.sty:254-256`]],
          target = [[`hintbox`, the block of the `paideia` role `hint`; `scholia-classic` assigns the role the skin `classic-run-in`, whose block draws the bold label run into the italic body]],
          reason = [[`rewrite` (4)]],
          rule = [[rename]],
          rewrite = {
            {environment = "hint", spec = "", to = "hintbox"},
          },
        },
      },
    },
    {
      id = [[numbered-items]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`question` and `\question`; `subquestion`]],
          definition = [[`numbering/scholia-numbering.sty:273-276`]],
          target = [[`paideia`: the item `question` and its sub-item, declared with the circled marker and a renaming key]],
          reason = [[`required` (1492, 248)]],
        },
        {
          former = [[`step` and `\step`]],
          definition = [[`numbering/scholia-numbering.sty:258-259`]],
          target = [[the consumer preamble, declared on the item mechanism of `paideia` with the squared marker]],
          reason = [[`moved` (176)]],
          undefined = {step = 3, names = {[[\step]]}},
        },
        {
          former = [[`\q`, `\subq`, `\s`]],
          definition = [[`numbering/scholia-numbering.sty:262`, `:279-280`]],
          target = [[the consumer preamble, declared on the same mechanism]],
          reason = [[`moved` (151, 19, 3)]],
          undefined = {step = 3, names = {[[\q]], [[\subq]], [[\s]]}},
        },
        {
          former = [[`\exstep`]],
          definition = [[`exercises/scholia-exercises.sty:247-252`]],
          target = [[the consumer preamble, declared on the same mechanism with a letter marker]],
          reason = [[`moved` (9)]],
          undefined = {step = 3, names = {[[\exstep]]}},
        },
        {
          former = [[`stepnum`]],
          definition = [[`numbering/scholia-numbering.sty:267-268`]],
          target = [[the consumer preamble, with `step`]],
          reason = [[`moved` (20)]],
        },
      },
    },
    {
      id = [[grading]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`gradebox`]],
          definition = [[`grading/scholia-grading.sty:55-65`]],
          target = [[the same name, produced as `<role>box` for the `paideia` role `grade`]],
          reason = [[`generated`]],
        },
        {
          former = [[`\gradeq`]],
          definition = [[`grading/scholia-grading.sty:144-146`]],
          target = [[`paideia`: `\gradepoints{<points>}`, the command form `points` of the role `grade`; the skin places the points on the line]],
          reason = [[`rewrite` (203)]],
          rule = [[rename]],
          rewrite = {
            {command = "gradeq", spec = "m", output = "\\gradepoints{#1}"},
          },
        },
        {
          former = [[`\gradeitem`, `\gradetotal`]],
          definition = [[`grading/scholia-grading.sty:68-78`]],
          target = [[`paideia`: the same names, each drawing a table `scale` of one row inside the grade box]],
          reason = [[`moved`]],
        },
        {
          former = [[`graderubric`, `\gradedetailedrow`, `\gradedetailedrowlist`]],
          definition = [[`grading/scholia-grading.sty:209-236`, `:238-256`]],
          target = [[`paideia`: the environment `rubric`, a table `rubric` whose rows are `\criterion{<label>}{<criteria>}{<points>}`; the positional widths are dropped]],
          reason = [[`rewrite` (1)]],
          rule = [[arguments]],
          rewrite = {
            {environment = "graderubric", spec = "o o", to = "rubric", lossy = {{arg = 1, message = "the column widths of graderubric have no replacement"}, {arg = 2, message = "the column widths of graderubric have no replacement"}}},
            {command = "gradedetailedrow", spec = "m m m", output = "\\criterion{#1}{#2}{#3}"},
            {command = "gradedetailedrowlist", spec = "m m m", output = "\\criterion{#1}{#2}{#3}"},
          },
        },
      },
    },
    {
      id = [[disclosure]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`\solutionBlank`, `\solutionDotsBlank`]],
          definition = [[`base/scholia-text.sty:61-62`]],
          target = [[`\answer`, the disclosure command of `paideia`: `\answer[width=<width>]{<answer>}` and `\answer[placeholder=dots, count=<n>]{<answer>}`]],
          reason = [[`rewrite` (477, 256)]],
          rule = [[arguments]],
          rewrite = {
            {command = "solutionBlank", spec = "m m", output = "\\answer#keys{#2}", keys = {"width=#1"}},
            {command = "solutionDotsBlank", spec = "m m", output = "\\answer#keys{#2}", keys = {"placeholder=dots", "count=#1"}},
          },
        },
        {
          former = [[`\dotsBlank`]],
          definition = [[`base/scholia-text.sty:46-55`]],
          target = [[`paideia`: `\answer[placeholder=dots, count=<n>, policy=blank]{}`, so that the dots remain when the document default is `shown`]],
          reason = [[`rewrite` (32)]],
          rule = [[arguments]],
          rewrite = {
            {command = "dotsBlank", spec = "m", output = "\\answer#keys{}", keys = {"placeholder=dots", "count=#1", "policy=blank"}},
          },
        },
        {
          former = [[`\ForceSolutions`]],
          definition = [[`exercises/scholia-exercises.sty:27-29`]],
          target = [[unchanged; defined before the end of the preamble, the macro sets the policy to `shown` over the document-level default `disclosure/policy`, and the key `policy` of an answer overrides the macro]],
          reason = [[`build`]],
        },
        {
          former = [[`\solutionstrue`]],
          definition = [[`exercises/scholia-exercises.sty:19-24`]],
          target = [[`\paideiasetup{disclosure/policy=shown}`]],
          reason = [[`rewrite` (6)]],
          rule = [[setup]],
          rewrite = {
            {command = "solutionstrue", spec = "", output = "\\paideiasetup{disclosure/policy=shown}"},
          },
        },
      },
    },
    {
      id = [[competency-grids-and-resource-index]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`summaryTable`, `\summarySection`, `\summaryCompetenceStar`]],
          definition = [[`summary/scholia-summary.sty:71-123`]],
          target = [[`paideia-competencies`: the environment `competencies` on the table form; `\summarySection` becomes the group row `\competencygroup{<title>}`, and `\summaryCompetenceStar*` the row `\competency{<statement>}{<resources>}`, and every row draws the empty square; the unstarred form is dropped, since no document calls it]],
          reason = [[`rewrite` (20, 56, 237)]],
          rule = [[arguments]],
          rewrite = {
            {environment = "summaryTable", spec = "", to = "competencies"},
            {command = "summarySection", spec = "m", output = "\\competencygroup{#1}"},
            {command = "summaryCompetenceStar", spec = "s m m", output = "\\competency{#2}{#3}", star = "the unstarred \\summaryCompetenceStar has no replacement; the call stays"},
          },
        },
        {
          former = [[`indexTypeTable`, `\indexEntry`]],
          definition = [[`summary/scholia-summary.sty:166-224`]],
          target = [[`paideia-resources`: the environment `resourceindex{<type>}` on the table form; `\indexEntry` becomes the row `\resource{<number>}{<title>}`; the header row of the starred form is dropped, since no document draws it]],
          reason = [[`rewrite` (63, 184)]],
          rule = [[arguments]],
          rewrite = {
            {environment = "indexTypeTable", spec = "s m", to = "resourceindex", args = "{#2}", arg_values = {[2] = "types"}, lossy = {{arg = 1, message = "the header row of the starred indexTypeTable has no replacement"}}},
            {command = "indexEntry", spec = "m m", output = "\\resource{#1}{#2}"},
          },
        },
      },
    },
    {
      id = [[sequences-of-scholia]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`sessionList`, `\sessionItem`]],
          definition = [[`progression/scholia-progression.sty:44-89`]],
          target = [[`scholia-sequence`: the sequence `course`, declared by the deck with `\scholiaDeclareSequence{course}{form=list}`; `\sessionItem{<n>}{<title>}` becomes `\scholiaDeclareStage{course}{<n>}{title={<title>}}`, and `sessionList` with the current session `<n>` becomes `\scholiasequence[current=<n>]{course}`, with an empty `current` for `0`, which the classic list draws in black where the former list drew every session in grey; the spacing argument becomes the key `sequence/stage skip` of `\scholiaclassicsetup`]],
          reason = [[`rewrite` (37, 22)]],
          rule = [[declarations]],
          rewrite = {
            {environment = "sessionList", spec = "o m", handler = "session-list"},
            {command = "sessionItem", spec = "m m", handler = "session-stage"},
          },
        },
        {
          former = [[`\outlineStep`, `\outlineArrow`]],
          definition = [[`progression/scholia-outline.sty:117-153`]],
          target = [[`scholia-sequence`: `\scholiaDeclareStage` and `\scholiaDeclareLink`, each naming a sequence declared by `\scholiaDeclareSequence`; the position of a stage and the path of a link move into the group `engine/tikz`, which the diagram skin of `scholia-classic` reads to draw each link as an arrow]],
          reason = [[`rewrite` (28, 23)]],
          rule = [[declarations]],
          rewrite = {
            {command = "outlineStep", spec = "m m m m m m", handler = "outline-step"},
            {command = "outlineArrow", spec = "m m m", handler = "outline-link"},
          },
        },
        {
          former = [[`\outlineRender`]],
          definition = [[`progression/scholia-outline.sty:272-281`]],
          target = [[`scholia-sequence`: `\scholiasequence`, the class-independent command that draws a declared sequence from its name]],
          reason = [[`rewrite` (5)]],
          rule = [[declarations]],
          rewrite = {
            {command = "outlineRender", spec = "m", handler = "outline-render"},
          },
        },
        {
          former = [[`\outlineFrame`]],
          definition = [[`progression/scholia-outline.sty:286-292`]],
          target = [[a Beamer frame that holds `\scholiasequence`; the rewrite writes the current frame title into the frame]],
          reason = [[`rewrite` (13)]],
          rule = [[region]],
          rewrite = {
            {command = "outlineFrame", spec = "m", handler = "outline-frame"},
          },
        },
        {
          former = [[`\outlineSet`]],
          definition = [[`progression/scholia-outline.sty:96`]],
          target = [[`\scholiaclassicsetup`, the setup command of `scholia-classic`, with the `sequence` subtree]],
          reason = [[`rewrite` (3)]],
          rule = [[setup]],
          rewrite = {
            {command = "outlineSet", spec = "m", handler = "outline-setup"},
          },
        },
      },
    },
    {
      id = [[marks-of-semeia]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`\scholiaicon`]],
          definition = [[`base/scholia-graphics.sty:126-143`]],
          target = [[`\semeiaicon`, with a registered name; a file name raises an error that names `\semeiaDeclareIcon`, and the rewrite replaces each file name of the registered set with its name]],
          reason = [[`rewrite` (32)]],
          rule = [[icon-files]],
          rewrite = {
            {command = "scholiaicon", spec = "o m", handler = "icon"},
          },
        },
        {
          former = [[`/scholia/icon`: `height`]],
          definition = [[`base/scholia-graphics.sty:61-67`]],
          target = [[the key `height` of `\semeiaicon`, whose default `\semeiasetup` sets]],
          reason = [[`rewrite` (8)]],
          rule = [[option-keys]],
        },
        {
          former = [[`/scholia/icon`: `color`]],
          definition = [[`base/scholia-graphics.sty:58`, defaults at `:76-95`]],
          target = [[the key `color` of `\semeiaicon`; a role icon takes the colour that the title of its role sets, and a table keeps the colours of two icons of no role, the star and the outlined down arrow]],
          reason = [[`rewrite`]],
          rule = [[option-keys]],
        },
        {
          former = [[`\scholiaArrow`]],
          definition = [[`base/scholia-graphics.sty:176`]],
          target = [[`\semeiaarrow`, the inline arrow, with the values `left` and `right` of the key `direction` exchanged, because the former arrow drew right for `left` and left for `right`; the tapered arrow is a separate TikZ `pic`]],
          reason = [[`rewrite` (4)]],
          rule = [[rename]],
          rewrite = {
            {command = "scholiaArrow", spec = "o m", output = "\\semeiaarrow#keys", keys = {"color={#2}", "#1"},
              -- The former arrow drew right for left, and left for right; the new
              -- value names the direction that the release drew.
              values = {direction = {left = "right", right = "left"}}},
          },
        },
        {
          former = [[`/scholia/arrow`: `direction`, `length`, `width`, `shaft`, `head`, `opacity`, `border`, `border width`]],
          definition = [[`semeia/src/semeia-shapes.sty:47-58`, the keys of `\semeiaarrow`, which `\scholiaArrow` passes on]],
          target = [[keys of `\semeiaarrow`]],
          reason = [[`rewrite`]],
          rule = [[option-keys]],
        },
        {
          former = [[`\fadedoval`]],
          definition = [[`beamer/scholia-utilities.sty:45`]],
          target = [[`\semeiahalo`]],
          reason = [[`rewrite` (13)]],
          rule = [[rename]],
          rewrite = {
            {command = "fadedoval", spec = "o m", output = "\\semeiahalo#keys{#2}", keys = {"#1"}},
          },
        },
        {
          former = [[`/scholia/fadedoval`: `color`, `horizontal radius`, `vertical radius`, `text width`, `inner tint`, `outer tint`, `baseline skip`]],
          definition = [[`semeia/src/semeia-shapes.sty:211-220`, the keys of `\semeiahalo`, which `\fadedoval` passes on]],
          target = [[keys of `\semeiahalo`]],
          reason = [[`rewrite`]],
          rule = [[option-keys]],
        },
      },
    },
    {
      id = [[interfaces-that-leave-scholia]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`\setobjective`]],
          definition = [[`beamer/scholia-headline.sty:40` at commit `321166c`]],
          target = [[`\SlateFlowBannerStatement` of SlateFlow. The rewrite skips a document that loads a package or a preamble file listed in an option of the script. The migration of the first consumer lists its preamble file, which defines `\setobjective` on that command.]],
          reason = [[`rewrite` (59)]],
          rule = [[conditional]],
          rewrite = {
            {command = "setobjective", spec = "m", output = "\\SlateFlowBannerStatement{#1}"},
          },
        },
        {
          former = [[`\scholiaBeamerSetup`]],
          definition = [[`beamer/scholia-headline.sty:81` at commit `321166c`]],
          target = [[`\SetKeys[slateflow]{layout=<layout>}`, which selects a layout of the outer theme of SlateFlow, and `\setbeamercolor`]],
          reason = [[`rewrite` (9)]],
          rule = [[setup]],
          rewrite = {
            {command = "scholiaBeamerSetup", spec = "m", handler = "beamer-setup"},
          },
        },
        {
          former = [[`\titlebackground`]],
          definition = [[`beamer/scholia-utilities.sty:25-31` at commit `8128c09`]],
          target = [[the Beamer template `background canvas`]],
          reason = [[`moved` (4)]],
          undefined = {step = 4, names = {[[\titlebackground]]}},
        },
        {
          former = [[`\bottomtext`]],
          definition = [[`beamer/scholia-utilities.sty:22`]],
          target = [[the consumer preamble]],
          reason = [[`moved` (1)]],
          undefined = {step = 3, names = {[[\bottomtext]]}},
        },
        {
          former = [[`\code`; listing styles `scholiaCode`, `python`, `inlinecode`]],
          definition = [[`base/scholia-code.sty:29-113`]],
          target = [[the consumer preamble]],
          reason = [[`moved` (550)]],
          undefined = {step = 3, names = {[[\code]]}},
        },
        {
          former = [[`\StackRel`]],
          definition = [[`math/scholia-math.sty:14-28` at commit `8128c09`]],
          target = [[the consumer preamble]],
          reason = [[`moved` (8)]],
          undefined = {step = 3, names = {[[\StackRel]]}},
        },
        {
          former = [[`\tikzmarknode`]],
          definition = [[`math/scholia-math.sty:36-39` at commit `8128c09`]],
          target = [[the TikZ library `tikzmark`, which defines the same command]],
          reason = [[`moved` (7)]],
          undefined = {step = 3, names = {[[\tikzmarknode]]}},
        },
        {
          former = [[`\highlight`]],
          definition = [[`base/scholia-text.sty:28-32`]],
          target = [[`\hl` of the package `soul`]],
          reason = [[`moved` (4)]],
          undefined = {step = 3, names = {[[\highlight]]}},
        },
      },
    },
    {
      id = [[keys-and-styles]],
      header = {[[Former interface]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`/scholia/card`: `title`]],
          definition = [[`cards/scholia-cards-framework.sty:55`]],
          target = [[the title slot `title` of `ideabox`]],
          reason = [[`rewrite` (11)]],
          rule = [[option-keys]],
        },
        {
          former = [[`tcolorbox` key `box icon`]],
          definition = [[`base/scholia-factories.sty:95-99`]],
          target = [[the portable key `icon`, with a registered name]],
          reason = [[`rewrite` (3)]],
          rule = [[option-keys]],
        },
        {
          former = [[raw `tcolorbox` keys on boxes and marks]],
          definition = [[`base/scholia-factories.sty:115-122`; `callouts/scholia-callouts-framework.sty:217-225`]],
          target = [[the group `engine/tcolorbox={…}`; a colour key that restates one base colour becomes `color`]],
          reason = [[`rewrite`]],
          rule = [[option-keys]],
        },
        {
          former = [[`tcolorbox` style `centered`]],
          definition = [[`callouts/scholia-callouts-framework.sty:204-206`]],
          target = [[the portable key `title align=center`, which every block skin reads]],
          reason = [[`rewrite` (53)]],
          rule = [[rename-keys]],
        },
        {
          former = [[`/scholia/outline`: `box width`, `box height`, `box font`, `scale`]],
          definition = [[`progression/scholia-outline.sty:72-93`]],
          target = [[the keys `stage width`, `stage height`, `stage font` and `scale` of the sequence-diagram skin, in the `sequence` subtree of the setup command of `scholia-classic`]],
          reason = [[`rewrite` (3, 3, 1, 1)]],
          rule = [[setup]],
        },
        {
          former = [[`/scholia/outline`: `frame title`]],
          definition = [[`progression/scholia-outline.sty:78`, `:90`]],
          target = [[the frame title that the rewrite of `\outlineFrame` writes into the frame]],
          reason = [[`rewrite` (1)]],
          rule = [[setup]],
        },
        {
          former = [[`/scholia/beamer`: `headline mode` with the values `objective`, `frametitle` and `progressbar`; `frametitle underline color`; `progress color`]],
          definition = [[`beamer/scholia-headline.sty:56-66` at commit `321166c`]],
          target = [[the option `layout` of SlateFlow with the values `banner`, `title-banner` and `progress-bar`; the Beamer colours `slateflow title rule` and `slateflow progress bar`]],
          reason = [[`rewrite`]],
          rule = [[setup]],
        },
      },
    },
    {
      id = [[colour-names]],
      header = {[[Former name]], [[Definition]], [[Target]], [[Reason]]},
      rows = {
        {
          former = [[`scholia-warning`, `scholia-definition`, `scholia-tip`, `scholia-method`, `scholia-notation`, `scholia-theorem`, `scholia-remark`, `scholia-question`, `scholia-proof`, `scholia-objective`, `scholia-error`, `scholia-instruction`]],
          definition = [[`base/scholia-colors.sty:24`, `:34-44`]],
          target = [[the colour names `scholia-<role>` of the role entries of `scholia` and `scholia-math`]],
          reason = [[`required`]],
        },
        {
          former = [[`scholia-summary-light`]],
          definition = [[`base/scholia-colors.sty:52`]],
          target = [[`scholia-summary`: the colour of the role `summary` takes this value, and the skin `classic-outlined` draws the light frame in the tints of the colour of the role]],
          reason = [[`required`]],
        },
        {
          former = [[`scholia-idea`]],
          definition = [[`base/scholia-colors.sty:55`]],
          target = [[the colour name of the role `idea`]],
          reason = [[`required`]],
        },
        {
          former = [[`scholia-notion`, `scholia-exercise`, `scholia-solution`, `scholia-assessment`, `scholia-autocheck`, `scholia-keypoint`, `scholia-research`, `scholia-summary`, `scholia-presentation`, `scholia-diagnostic`]],
          definition = [[`base/scholia-colors.sty:21-31`]],
          target = [[`paideia-resource-<type>` for the resource types of `paideia-defaults`, such as `paideia-resource-method`, with `paideia-resource-knowledge` in place of `scholia-notion` and `paideia-resource-selfcheck` in place of `scholia-autocheck`]],
          reason = [[`required`]],
        },
        {
          former = [[`codebackground`, `codebg`, `keywordcolor`, `stringcolor`, `commentcolor`, `functioncolor`, `numbercolor`, `operatorcolor`, `identifiercolor`]],
          definition = [[`base/scholia-code.sty:14-21`, `:99`]],
          target = [[the consumer preamble, with the listing styles]],
          reason = [[`moved`]],
        },
      },
    },
  },
  -- The deletion registry of the inventory: the names without known use, by
  -- group, and each duplicate with the name that replaces it.
  deleted = {
    no_known_use = {
      {group = [[blocks]], names = {[[cardbox]], [[\NewScholiaCardType]]}},
      {group = [[typed_pages]], names = {[[typedpagefull]], [[\typedPageLabel]], [[\typedPageRef]]}},
      {group = [[exercises]], names = {[[furtherreading]], [[\resetexsteps]]}},
      {group = [[numbering]], names = {[[squareditem]], [[squaredsubitem]], [[circleditem]], [[circledsubitem]], [[\squaremark]], [[\squaresubmark]], [[\circmark]], [[\circsubmark]], [[substep]], [[\subs]], [[\thestepnum]]}},
      {group = [[grading]], names = {[[gradetable]], [[\graderow]], [[\graderowtotal]], [[\gradeinline]], [[gradesummary]], [[\resetgradepoints]], [[\addgradepoints]], [[\showgradetotal]], [[\gradeitemtracked]]}},
      {group = [[disclosure]], names = {[[\fillBlank]], [[\blankLine]], [[\hide]], [[\hideNoUnderline]], [[\Hide]], [[\revealAll]], [[\hideAll]], [[\ifsolutions]], [[\solutionsfalse]]}},
      {group = [[summaries]], names = {[[\summaryCompetence]]}},
      {group = [[slides]], names = {[[\currentobjective]], [[\ObjectiveIconPath]]}},
      {group = [[code]], names = {[[scholialisting]], [[pythonlisting]]}},
      {group = [[layout]], names = {[[\chapterBlock]], [[\sectionBlock]], [[\notionLine]], [[\inlineframebox]], [[\annotationBox]]}},
      {group = [[math]], names = {[[\ReplacementArrow]], [[ReplacementPicture]]}},
      {group = [[icon_keys]], names = {[[raise]], [[fallback]]}},
      {group = [[card_keys]], names = {[[icon]], [[color]], [[box options]], [[fill tint]], [[border tint]], [[badge tint]], [[label fill]], [[label border tint]], [[badge size]], [[badge xshift]], [[label xshift]], [[top padding]], [[icon height]]}},
      {group = [[outline_keys]], names = {[[arrow style]], [[vspace top]]}},
      {group = [[beamer_keys]], names = {[[objective icon]], [[progress background color]], [[progress thickness]], [[show frame number]]}},
      {group = [[summary_values]], names = {[[\summaryHeaderBgColor]], [[\summaryHeaderTextColor]], [[\summarySectionBgColor]], [[\summarySectionFrameColor]], [[\summaryDefaultRuleColor]], [[\summaryRowColor]]}},
      {group = [[summary_commands]], names = {[[\summarySetRowColor]], [[\summaryResetRowColor]], [[\summaryCheckEmpty]], [[\summaryCheckDone]]}},
      {group = [[tcolorbox_styles]], names = {[[inlineframe]], [[callout layout]], [[callout titleonly]], [[exo_base]], [[exo_guide]], [[exo_semiguide]], [[exo_autonome]], [[exo_modelisation]], [[exo_correction]], [[bareme_box_style]]}},
      {group = [[tikz_styles]], names = {[[icon]], [[callout tikznode]], [[example tikznode]], [[defnode]], [[theoremnode]], [[warningnode]], [[tipnode]], [[exnode]], [[smallexnode]], [[session-circle-base]], [[session-circle-current]], [[session-circle-other]], [[scholia outline box]], [[scholia outline active]], [[scholia outline neutral]], [[scholia outline dimmed]], [[scholia outline arrow]]}},
      {group = [[colours]], names = {[[exotitle]], [[questionenoncebg]], [[bareme-color]], [[scholia-highlight]], [[scholia-hide-placeholder]], [[scholia-hide-revealed]], [[scholia-hide-reveal]], [[scholia-hide-underline]]}},
      {group = [[state]], names = {[[exonum]], [[\theexonum]], [[\currentexonum]], [[\currentexotitle]], [[\currentexodiff]], [[exoitem]], [[\exocolsep]], [[baremePoints]], [[\ifsummaryColoredRows]], [[\summaryColoredRowstrue]], [[\summaryColoredRowsfalse]], [[\currentIndexType]], [[\currentSession]], [[\sessionindex]], [[\sessioncircle]], [[\sessiontextcolor]]}},
    },
    duplicate_of = {
      {name = [[\gradesubq]], replacement = [[\gradeq]]},
      {name = [[\gradeinlinestar]], replacement = [[\gradeinline]]},
      {name = [[\gradecompetency]], replacement = [[\gradedetailedrow]]},
    },
  },
  -- The forms of the former roles, whose title syntax the script rewrites: a block
  -- took [<title>][<tcolorbox options>], and a mark [<tcolorbox options>]{<title>}.
  -- A call whose optional argument holds only keys of this list is already migrated.
  -- The roles of title_blocks had a block alone, which took only [<title>].
  forms = {
    roles = {"warning", "definition", "tip", "method", "notation", "objective", "theorem", "remark",
      "error", "instruction", "question", "summary", "proof"},
    title_blocks = {"grade"},
    keys = {"title", "number", "provisional", "color", "icon", "skin", "title align", "title row",
      "width", "breakable"},
  },
  -- The former icon files: a file of the registered set keeps its stem as its name;
  -- three files changed their name; two icons drew a colour of their own, which
  -- the rewrite passes to the key color.
  icons = {
    registered = {["ban"] = true, ["book-marked"] = true, ["clipboard-check"] = true, ["cog"] = true, ["compass"] = true, ["component"] = true, ["file-stack"] = true, ["flag"] = true, ["goal"] = true, ["library-big"] = true, ["lightbulb"] = true, ["list-checks"] = true, ["loader"] = true, ["map-pin-check"] = true, ["map-pin-pen"] = true, ["map-pin-plus"] = true, ["megaphone"] = true, ["message-circle-question-mark"] = true, ["minimalist-bi-arrow-horizontal"] = true, ["minimalist-down-arrow"] = true, ["minimalist-down-arrow-outline"] = true, ["minimalist-light-bulb"] = true, ["minimalist-observation"] = true, ["minimalist-paper-1"] = true, ["minimalist-right-curve-arrow"] = true, ["pencil"] = true, ["pencil-line"] = true, ["pin"] = true, ["puzzle"] = true, ["search"] = true, ["search-check"] = true, ["star"] = true, ["telescope"] = true, ["triangle-alert"] = true},
    renamed = {
      ["minimalist-down-arrow-black"] = {name = "minimalist-down-arrow"},
      ["minimalist-down-arrow-white"] = {name = "minimalist-down-arrow-outline"},
      ["message-circle-question-mark-black"] = {name = "message-circle-question-mark", color = "black"},
    },
    colors = {
      ["minimalist-down-arrow-outline"] = "rgb,255:red,159;green,159;blue,159",
      ["star"] = "rgb,255:red,250;green,190;blue,25",
    },
  },
  -- The former types of resource whose name changed, wherever a type is an argument.
  types = {notion = "knowledge", autocheck = "selfcheck"},
  -- The reports of the script. fancyhdr lists the commands of fancyhdr, which the
  -- former package loaded and the new packages do not; page_style lists those that
  -- the class exam defines itself. loading maps each package of the release to
  -- the names whose use in a document calls for it, in the order of the loading
  -- lines that the report proposes for a line of the former package. migrated
  -- lists the packages of the release whose names the former package lacked: a
  -- bare \usepackage{scholia} in a document that loads one of them is a line of
  -- the new package.
  reports = {
    migrated = {"scholia-classic", "scholia-sequence", "paideia", "semeia", "semeia-icons", "semeia-shapes"},
    fancyhdr = {"fancyhead", "fancyfoot", "fancyhf", "fancypagestyle", "fancyheadoffset", "fancyfootoffset"},
    page_style = {"lhead", "chead", "rhead", "lfoot", "cfoot", "rfoot"},
    loading = {
      {package = "paideia", names = {"exercisebox", "solutionbox", "hintbox", "gradebox", "approachmark", "incolumns",
        "question", "subquestion", "answer", "gradepoints", "rubric", "criterion", "competencies", "competency",
        "resourceindex", "resource", "paideiaresource", "typedpage", "paideiasetup"}},
      {package = "scholia-math", names = {"definitionbox", "theorembox", "notationbox", "proofbox", "definitionmark",
        "theoremmark", "notationmark", "proofmark"}},
      {package = "scholia-sequence", names = {"scholiasequence", "scholiaDeclareSequence"}},
      {package = "semeia-icons", names = {"semeiaicon"}},
      {package = "semeia-shapes", names = {"semeiaarrow", "semeiahalo"}},
    },
  },
  -- The rename tables of step 2 of the migration guide, in the order of the guide.
  guide = {
    {
      id = [[blocks-and-marks]],
      header = {[[Former name]], [[Replacement]]},
      rows = {
        {former = [[`exampleillustration`]], replacement = [[`examplebox`]]},
        {former = [[`methodconcise`]], replacement = [[`methodbox` with the key `title row=false`]]},
        {former = [[`ideacard`]], replacement = [[`ideabox`]]},
        {former = [[key `title` of a card]], replacement = [[the title of `ideabox`]]},
        {former = [[`\methodHint{<text>}`]], replacement = [[`\methodmark[skin=classic-run-in, title={<text>}]`]]},
        {former = [[`\approachHint{<text>}`, `\approachHint*{<text>}`]], replacement = [[`\approachmark[title={<text>}]`, numbered from 1 in each exercise, solution and question item]]},
        {former = [[environment `hint`]], replacement = [[`hintbox`]]},
        {former = [[style `centered`]], replacement = [[key `title align=center`]]},
        {former = [[key `box icon`]], replacement = [[key `icon`, with an icon name]]},
        {former = [[a raw `tcolorbox` key]], replacement = [[the same key inside `engine/tcolorbox={…}`; a colour key that restates one base colour becomes `color`]]},
      },
    },
    {
      id = [[resource-tags-and-typed-pages]],
      header = {[[Former name]], [[Replacement]]},
      rows = {
        {former = [[`\<type>label`, such as `\exerciselabel`]], replacement = [[`\paideiaresource{<type>}`, such as `\paideiaresource{exercise}`]]},
        {former = [[starred form `\<type>label*`]], replacement = [[key `arrow` of `\paideiaresource`]]},
        {former = [[`\notionlabel`, type `notion`]], replacement = [[`\paideiaresource{knowledge}`, type `knowledge`]]},
        {former = [[`\autochecklabel`, type `autocheck`]], replacement = [[`\paideiaresource{selfcheck}`, type `selfcheck`]]},
        {former = [[`\summaryRef`]], replacement = [[`\paideiaresource{<type>}` with the keys `number` and `title`]]},
        {former = [[`\newTypedPage`]], replacement = [[environment `typedpage`, with the keys `type`, `reference`, `chapter` and `title`]]},
        {former = [[`summarypage`, `keypointpage`]], replacement = [[environment `typedpage` with the keys `type` and `frame`; `summarypage` also sets `headings=false`, and `keypointpage` sets `rules=false`]]},
        {former = [[`\Author`, `\Year`]], replacement = [[`\paideiasetup{typedpage/author=…, typedpage/year=…}`]]},
      },
    },
    {
      id = [[exercises-grading-and-answers]],
      header = {[[Former name]], [[Replacement]]},
      rows = {
        {former = [[`exauto`]], replacement = [[`exercisebox`; the second optional argument becomes the key `level`]]},
        {former = [[`exguided`, `exsemiguided`, `exmodel`]], replacement = [[`exercisebox` with `kind=guided`, `kind=semiguided` or `kind=modeling`]]},
        {former = [[`excorrection`]], replacement = [[`solutionbox`, or `paideiasolutionbox` under the class `exam`]]},
        {former = [[`extwocol`]], replacement = [[environment `incolumns`, with the keys `columns`, 2 by default, and `rule`, which replaces the argument `[separator]`]]},
        {former = [[`\qstatement`]], replacement = [[key `statement` of the item `question`]]},
        {former = [[`\gradeq`, `\gradesubq`]], replacement = [[`\gradepoints{<points>}`]]},
        {former = [[`\gradeitem`, `\gradetotal`]], replacement = [[the same names inside `gradebox`, whose title becomes the key `title`, as in `\begin{gradebox}[title={Exercise 1}]`]]},
        {former = [[`graderubric`, `\gradedetailedrow`, `\gradedetailedrowlist`]], replacement = [[the environment `rubric`, whose rows are `\criterion{<label>}{<criteria>}{<points>}`; the positional widths are dropped]]},
        {former = [[`\solutionBlank{<width>}{<answer>}`]], replacement = [[`\answer[width=<width>]{<answer>}`]]},
        {former = [[`\solutionDotsBlank{<n>}{<answer>}`]], replacement = [[`\answer[placeholder=dots, count=<n>]{<answer>}`]]},
        {former = [[`\dotsBlank{<n>}`]], replacement = [[`\answer[placeholder=dots, count=<n>, policy=blank]{}`]]},
        {former = [[`\solutionstrue`]], replacement = [[`\paideiasetup{disclosure/policy=shown}`]]},
      },
    },
    {
      id = [[summaries-indexes-and-sequences]],
      header = {[[Former name]], [[Replacement]]},
      rows = {
        {former = [[`summaryTable`]], replacement = [[the environment `competencies`]]},
        {former = [[`\summarySection{<title>}`]], replacement = [[`\competencygroup{<title>}`]]},
        {former = [[`\summaryCompetenceStar*{<statement>}{<resources>}`]], replacement = [[`\competency{<statement>}{<resources>}`; every row draws the empty square]]},
        {former = [[`indexTypeTable{<type>}`]], replacement = [[the environment `resourceindex{<type>}`, with `knowledge` in place of `notion` and `selfcheck` in place of `autocheck`; the header row of the starred form is dropped]]},
        {former = [[`\indexEntry{<number>}{<title>}`]], replacement = [[`\resource{<number>}{<title>}`]]},
        {former = [[`\sessionItem{<n>}{<title>}`]], replacement = [[`\scholiaDeclareStage{course}{<n>}{title={<title>}}`]]},
        {former = [[`sessionList` with the current session `<n>`]], replacement = [[`\scholiasequence[current=<n>]{course}`; the session `0` becomes an empty `current`. The former list drew every session in grey for `0`, whereas `scholia-classic` draws a list without a current stage in black]]},
        {former = [[`\outlineStep`, `\outlineArrow`]], replacement = [[`\scholiaDeclareStage`, `\scholiaDeclareLink`; the position and the path move into `engine/tikz={…}`]]},
        {former = [[`\outlineRender`]], replacement = [[`\scholiasequence`]]},
        {former = [[`\outlineFrame`, key `frame title`]], replacement = [[a frame that holds `\scholiasequence`, with the former frame title]]},
        {former = [[`\outlineSet`, keys `box width`, `box height`, `box font`, `scale`]], replacement = [[`\scholiaclassicsetup`, subtree `sequence`, keys `stage width`, `stage height`, `stage font`, `scale`]]},
      },
    },
    {
      id = [[icons-and-drawings]],
      header = {[[Former name]], [[Replacement]]},
      rows = {
        {former = [[`\scholiaicon{<file>}`]], replacement = [[`\semeiaicon{<icon name>}`, for each file of the former icon set]]},
        {former = [[key `height` of `/scholia/icon`]], replacement = [[key `height` of `\semeiaicon`]]},
        {former = [[`\scholiaArrow`]], replacement = [[`\semeiaarrow`, with `direction=left` and `direction=right` exchanged, so that each value names the direction that the former arrow drew]]},
        {former = [[keys of `/scholia/arrow`]], replacement = [[the keys of the same names of `\semeiaarrow`]]},
        {former = [[`\fadedoval`]], replacement = [[`\semeiahalo`]]},
        {former = [[keys of `/scholia/fadedoval`]], replacement = [[the keys of the same names of `\semeiahalo`]]},
      },
    },
    {
      id = [[beamer-headline]],
      header = {[[Former interface]], [[Replacement]]},
      rows = {
        {former = [[`\scholiaBeamerSetup{headline mode=frametitle}`]], replacement = [[`\SetKeys[slateflow]{layout=title-banner}`]]},
        {former = [[`\scholiaBeamerSetup{headline mode=progressbar}`]], replacement = [[`\SetKeys[slateflow]{layout=progress-bar}`]]},
        {former = [[`\setobjective{<statement>}`]], replacement = [[`\SlateFlowBannerStatement{<statement>}`]]},
        {former = [[key `frametitle underline color`]], replacement = [[`\setbeamercolor{slateflow title rule}{fg=<color>}`]]},
        {former = [[key `progress color`]], replacement = [[`\setbeamercolor{slateflow progress bar}{fg=<color>}`]]},
      },
    },
  },
}
