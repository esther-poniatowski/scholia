-- scholia/scripts/rewrite/cli.lua
-- The command scholia-rewrite: it rewrites the files of each document that its
-- arguments name, from the single package scholia of a commit from 8128c09 to
-- 4121fd4 to the four packages. It reports each call that it leaves or changes
-- with a loss, each call of a deleted name, of an internal name of the former
-- package or of a command that no package of the release defines, each use of a
-- package or a library that the former package loaded and the document no
-- longer loads, and each project definition of a name that a package of the
-- migrated document defines.
--
--   texlua scholia-rewrite [options] DOCUMENT...
--     --write             write the rewritten files; without it, print a diff
--     --keep NAME=FILE    leave the former command NAME unchanged in each document
--                         whose files include FILE, a path or a package name; FILE
--                         may list several files, separated by commas
--     --define NAME=VALUE give the macro NAME of a path its value
--     --verbatim ENV      read the environment ENV as a verbatim region
--
-- Each file is rewritten once, even when several documents read it, and a file
-- that defines a former command stays unchanged. The diff goes to the standard
-- output, the report to the standard error. The exit code is 0 without change
-- or report, 1 when a dry run finds changes, 2 when the report asks for an
-- action, and 3 on an error of usage. Three lines inform without asking for an
-- action: a file that defines a former command, \makeatletter and a catcode.

local files = require("rewrite.files")
local rules = require("rewrite.rules")
local edits = require("rewrite.edits")
local scanner = require("rewrite.scanner")
local keys = require("rewrite.keys")
local closure = require("rewrite.closure")
local release_names = require("rewrite-names")

local cli = {}

local USAGE = "usage: texlua scholia-rewrite [--write] [--keep NAME=FILE[,FILE]] [--define NAME=VALUE] [--verbatim ENV] DOCUMENT..."

-- The options and the documents of the arguments, or nil and a message.
function cli.parse(argv)
  local options = {write = false, keep = {}, defines = {}, verbatim = {}, documents = {}}
  local k = 1
  while k <= #argv do
    local a = argv[k]
    if a == "--write" then
      options.write = true
    elseif a == "--keep" or a == "--define" or a == "--verbatim" then
      local value = argv[k + 1]
      if not value then
        return nil, a .. " needs a value"
      end
      k = k + 1
      if a == "--verbatim" then
        options.verbatim[#options.verbatim + 1] = value
      else
        local name, rest = value:match("^\\?([%a@]+)=(.+)$")
        if not name then
          return nil, a .. " takes NAME=VALUE, not " .. value
        end
        if a == "--define" then
          options.defines[name] = rest
        else
          options.keep[#options.keep + 1] = {name = name, files = keys.items(rest)}
        end
      end
    elseif a:sub(1, 2) == "--" then
      return nil, "unknown option " .. a
    else
      options.documents[#options.documents + 1] = a
    end
    k = k + 1
  end
  if #options.documents == 0 then
    return nil, "no document"
  end
  return options
end

local function read(path)
  local file = io.open(path, "rb")
  if not file then
    return nil
  end
  local text = file:read("a")
  file:close()
  return text
end

local function line_of(text, position)
  local _, count = text:sub(1, math.max(position, 1)):gsub("\n", "")
  return count + 1
end

local function base(path)
  return (path:match("([^/]+)$") or path):gsub("%.%w+$", "")
end

-- The former commands that a file defines. The command \renewcommand of a name
-- that a rule rewrites as a definition, such as \Author, sets a value and does
-- not count. Any other definition of that name counts: the project then defines
-- the command, and other lines of the project may read its value.
local function defined_former_names(text, tokens, index)
  local names = {}
  local definers = {newcommand = true, renewcommand = true, providecommand = true, def = true,
    NewDocumentCommand = true, RenewDocumentCommand = true, ProvideDocumentCommand = true, DeclareDocumentCommand = true}
  local by_definition = {}
  local renew = index.commands.renewcommand
  for name in pairs(renew and renew.names or {}) do
    by_definition[name] = true
  end
  for k, token in ipairs(tokens) do
    if token.kind == "cs" and definers[token.name] then
      local args = scanner.arguments(tokens, k, token.name == "def" and "m" or "s m")
      local value = scanner.value(text, args[#args])
      local name = value and value:match("^%s*\\([%a@]+)%s*$")
      local former = index.commands[name] or by_definition[name]
      if name and former and not (by_definition[name] and token.name == "renewcommand") then
        names[#names + 1] = name
      end
    end
  end
  return names
end

-- The stages that the files of a document declare, by sequence: the numbers of
-- \sessionItem for the sequence course and of \outlineStep for the sequence
-- outline. The set of a sequence is open when one of its numbers is a parameter
-- or a macro, whose value the scan cannot read.
local STAGE_COMMANDS = {sessionItem = "course", outlineStep = "outline"}
local function declared_stages(paths, verbatim)
  local stages = {}
  for _, path in ipairs(paths) do
    local text = read(path)
    local tokens = text and scanner.tokenize(text, {verbatim = verbatim}) or {}
    for k, token in ipairs(tokens) do
      local sequence = token.kind == "cs" and STAGE_COMMANDS[token.name]
      if sequence then
        stages[sequence] = stages[sequence] or {names = {}, open = false}
        local n = keys.trim(scanner.value(text, scanner.arguments(tokens, k, "m")[1]) or "")
        if n:match("^%d+$") then
          stages[sequence].names[tostring(tonumber(n))] = true
        else
          stages[sequence].open = true
        end
      end
    end
  end
  return stages
end

-- The commands, the environments and the counters that a file defines, as three
-- sets of names. An item of \paideiaDeclareItem is both a command and an
-- environment.
local COMMAND_DEFINERS = {newcommand = true, renewcommand = true, providecommand = true, def = true,
  NewDocumentCommand = true, RenewDocumentCommand = true, ProvideDocumentCommand = true, DeclareDocumentCommand = true,
  DeclareRobustCommand = true}
local ENVIRONMENT_DEFINERS = {newenvironment = true, renewenvironment = true, NewDocumentEnvironment = true,
  RenewDocumentEnvironment = true, ProvideDocumentEnvironment = true, DeclareDocumentEnvironment = true,
  newtcolorbox = true, renewtcolorbox = true, NewTColorBox = true, RenewTColorBox = true,
  ProvideTColorBox = true, DeclareTColorBox = true}
-- The definers that stop the build on a name already defined; the other
-- definers replace the definition or keep it without an error.
local STOPPERS = {newcommand = true, NewDocumentCommand = true, newenvironment = true, NewDocumentEnvironment = true,
  newtcolorbox = true, NewTColorBox = true}
-- The definers that redefine a name on purpose, which the report of collisions skips.
local RENEWERS = {renewcommand = true, RenewDocumentCommand = true, renewenvironment = true,
  RenewDocumentEnvironment = true, renewtcolorbox = true, RenewTColorBox = true}

local function defined_names(text, tokens)
  local command_definers, environment_definers = COMMAND_DEFINERS, ENVIRONMENT_DEFINERS
  local commands, environments, counters = {}, {}, {}
  for k, token in ipairs(tokens) do
    if token.kind == "cs" and token.name == "newcounter" then
      local name = keys.trim(scanner.value(text, scanner.arguments(tokens, k, "m")[1]) or "")
      if name ~= "" then
        counters[name] = true
      end
    elseif token.kind == "cs" and command_definers[token.name] then
      local args = scanner.arguments(tokens, k, token.name == "def" and "m" or "s m")
      local name = (scanner.value(text, args[#args]) or ""):match("^%s*\\([%a@]+)%s*$")
      if name then
        commands[name] = true
      end
    elseif token.kind == "cs" and environment_definers[token.name] then
      local args = scanner.arguments(tokens, k, "s o m")
      local name = keys.trim(scanner.value(text, args[#args]) or "")
      if name ~= "" then
        environments[name] = true
      end
    elseif token.kind == "cs" and token.name == "paideiaDeclareItem" then
      local name = keys.trim(scanner.value(text, scanner.arguments(tokens, k, "m")[1]) or "")
      if name ~= "" then
        commands[name] = true
        environments[name] = true
      end
    end
  end
  return commands, environments, counters
end

-- The packages of the loading lines that replace the former package in a document,
-- from the new names that its rewritten files use, a counter among them, except
-- the names that the document defines itself.
local function replacement_lines(data, texts, defined)
  local used = {}
  local counter_command = {}
  for _, name in ipairs(data.counters.commands) do
    counter_command[name] = true
  end
  for _, text in ipairs(texts) do
    for _, token in ipairs(scanner.tokenize(text)) do
      if token.kind == "cs" then
        used[token.name] = true
      end
    end
    for name in text:gmatch("\\begin%s*{([%a@*]+)}") do
      used[name] = true
    end
    for command, counter in text:gmatch("\\(%a+)%s*{%s*([%w@%-]+)%s*}") do
      if counter_command[command] then
        used[counter] = true
      end
    end
  end
  local lines = {}
  local paideia = false
  for _, entry in ipairs(data.reports.loading) do
    for _, name in ipairs(entry.names) do
      if used[name] and not defined[name] then
        lines[#lines + 1] = "\\usepackage{" .. entry.package .. "}"
        paideia = paideia or entry.package == "paideia"
        break
      end
    end
  end
  if not paideia then
    table.insert(lines, 1, "\\usepackage{scholia}")
  end
  lines[#lines + 1] = "\\usepackage{scholia-classic}"
  return lines
end

-- Runs the command; out and err receive the diff and the report.
function cli.run(argv, out, err, data)
  local options, problem = cli.parse(argv)
  if not options then
    err:write(problem .. "\n" .. USAGE .. "\n")
    return 3
  end
  local index = rules.index(data)
  local report = {}
  local action = false
  local function add(path, text, position, message, requires_action)
    report[#report + 1] = path .. ":" .. (text and line_of(text, position) or 1) .. ": " .. message
    action = action or requires_action ~= false
  end

  -- The files and the packages of each document.
  local documents = {}
  for _, main in ipairs(options.documents) do
    if not read(main) then
      err:write("the document " .. main .. " cannot be read\n")
      return 3
    end
    local dir = main:match("^(.*)/[^/]*$") or "."
    local collected = files.collect(main, {defines = options.defines, verbatim = options.verbatim})
    local document = {main = main, dir = dir, files = {}, packages = {}}
    for _, relative in ipairs(collected.files) do
      document.files[#document.files + 1] = files.normalize(relative:sub(1, 1) == "/" and relative or (dir .. "/" .. relative))
    end
    for _, name in ipairs(collected.packages) do
      document.packages[name] = true
    end
    document.unresolved = #collected.unresolved
    for _, item in ipairs(collected.unresolved) do
      local from = files.normalize(item.file:sub(1, 1) == "/" and item.file or (dir .. "/" .. item.file))
      report[#report + 1] = from .. ":" .. item.line .. ": the load of " .. item.argument .. " stays unresolved: " .. item.reason
      action = true
    end
    local main_text = read(main)
    document.class = main_text:match("\\documentclass%s*%b[]%s*{([^}]*)}") or main_text:match("\\documentclass%s*{([^}]*)}")
    documents[#documents + 1] = document
  end

  -- The kept names of each file: a name is kept in a file when one of the
  -- documents that read the file includes a file of its option.
  local kept = {}
  for _, document in ipairs(documents) do
    for _, keep in ipairs(options.keep) do
      local matches = false
      for _, wanted in ipairs(keep.files) do
        if document.packages[wanted] or document.packages[base(wanted)] then
          matches = true
        end
        for _, path in ipairs(document.files) do
          if path == files.normalize(wanted) or base(path) == base(wanted) and wanted:find("/", 1, true) == nil then
            matches = true
          end
        end
      end
      if matches then
        for _, path in ipairs(document.files) do
          kept[path] = kept[path] or {}
          kept[path][keep.name] = true
        end
      end
    end
  end

  -- Each file once, in the order of the documents and of their files.
  local results, order, originals = {}, {}, {}
  for _, document in ipairs(documents) do
    local context = {stages = declared_stages(document.files, options.verbatim)}
    document.texts = {}
    for _, path in ipairs(document.files) do
      if not results[path] then
        local text = read(path)
        originals[path] = text
        order[#order + 1] = path
        local tokens = scanner.tokenize(text, {verbatim = options.verbatim})
        local defined = defined_former_names(text, tokens, index)
        if #defined > 0 then
          add(path, nil, 1, "the file defines the former command \\" .. defined[1]
            .. ", so the script leaves the file unchanged", false)
          results[path] = {text = text, notes = {}}
        else
          results[path] = rules.rewrite(text, data, {verbatim = options.verbatim, context = context, keep = kept[path]})
          for _, note in ipairs(results[path].notes) do
            add(path, text, note.position, note.message, note.action)
          end
        end
      end
      document.texts[#document.texts + 1] = results[path].text
    end
  end

  -- The commands, the environments and the counters that the files of each
  -- document define, and the names that they define as commands or environments.
  for _, document in ipairs(documents) do
    document.commands, document.environments, document.counters, document.defined = {}, {}, {}, {}
    for _, path in ipairs(document.files) do
      local found = {defined_names(originals[path], scanner.tokenize(originals[path], {verbatim = options.verbatim}))}
      for n, field in ipairs({"commands", "environments", "counters"}) do
        for name in pairs(found[n]) do
          document[field][name] = true
          if n < 3 then
            document.defined[name] = true
          end
        end
      end
    end
  end

  -- The loading lines of the former package in each document, once per line
  -- with the packages of every document that reads it.
  local sites, site_order = {}, {}
  for _, document in ipairs(documents) do
    -- A line of the new package scholia holds no option and no path, in a
    -- document that loads a package whose name the former package lacked.
    local migrated = false
    for _, name in ipairs(data.reports.migrated) do
      migrated = migrated or document.packages[name] == true
    end
    for _, path in ipairs(document.files) do
      local text = originals[path]
      local tokens = scanner.tokenize(text, {verbatim = options.verbatim})
      for k, token in ipairs(tokens) do
        if token.kind == "cs" then
          local name = token.name
          if name == "usepackage" or name == "RequirePackage" then
            local args = scanner.arguments(tokens, k, "o m")
            for item in (scanner.value(text, args[2]) or ""):gmatch("[^,]+") do
              local loaded = keys.trim(item)
              local option_list = scanner.value(text, args[1]) or ""
              if base(loaded) == "scholia" and (loaded ~= "scholia" or keys.trim(option_list) ~= "" or not migrated) then
                local lines = replacement_lines(data, document.texts, document.defined)
                local extra = {}
                for _, option in ipairs(keys.items(option_list)) do
                  if option == "french" or option == "english" then
                    if not document.packages.babel and not document.packages.polyglossia then
                      extra[#extra + 1] = "\\usepackage[" .. option .. "]{babel}"
                    end
                  elseif option == "solutions" then
                    extra[#extra + 1] = "\\paideiasetup{disclosure/policy=shown}"
                  end
                end
                local key = path .. "#" .. token.first
                local site = sites[key]
                if not site then
                  site = {path = path, text = text, position = token.first, lines = {}, extra = {}}
                  sites[key] = site
                  site_order[#site_order + 1] = key
                end
                for _, line in ipairs(extra) do
                  site.extra[line] = true
                end
                for _, line in ipairs(lines) do
                  site.lines[line] = true
                end
              end
            end
          end
        end
      end
    end
  end

  local ORDER = {"\\usepackage{scholia}", "\\usepackage{paideia}", "\\usepackage{scholia-math}",
    "\\usepackage{scholia-sequence}", "\\usepackage{semeia-icons}", "\\usepackage{semeia-shapes}",
    "\\usepackage{scholia-classic}"}
  for _, key in ipairs(site_order) do
    local site = sites[key]
    local lines = {}
    for line in pairs(site.extra) do
      lines[#lines + 1] = line
    end
    table.sort(lines)
    if site.lines["\\usepackage{paideia}"] then
      site.lines["\\usepackage{scholia}"] = nil
    end
    for _, line in ipairs(ORDER) do
      if site.lines[line] then
        lines[#lines + 1] = line
      end
    end
    add(site.path, site.text, site.position, "the former package loads here; step 1 of the migration guide replaces this line with "
      .. table.concat(lines, " "))
  end

  -- The uses of a package or a library that the former package loaded and that
  -- the document no longer loads, once per loading line and document, in a
  -- document whose loads all resolve. The loads of a document after the
  -- migration are its packages, its class and the libraries that its files
  -- load, with each load that the files of these loads make in the TeX tree,
  -- and the packages of the lines that replace the former package; the
  -- options most and all of tcolorbox load every library, and many loads six.
  -- A pattern counts no match at the top level of the options of a tcolorbox,
  -- where each key is a key of tcolorbox, such as its key drop shadow.
  local TCOLORBOX_SETS = {most = "all", all = "all",
    many = {"skins", "breakable", "raster", "hooks", "theorems", "fitting"}}
  local LISTS = {itemize = true, enumerate = true, description = true}
  local LIST_WORDS = {nosep = true, noitemsep = true, nolistsep = true, wide = true, resume = true,
    ["resume*"] = true}
  -- The text without its comments, each comment replaced by spaces, so that a
  -- position in it is a position in the text.
  local function uncommented(text)
    return (text:gsub("(\\?)(%%[^\n]*)", function(escape, comment)
      if escape == "\\" then
        return nil
      end
      return string.rep(" ", #comment)
    end))
  end
  local function migrated_loads(document)
    local loads = {["class:" .. (document.class or "")] = true}
    for name in pairs(document.packages) do
      loads["package:" .. name] = true
    end
    local function library(kind, name)
      local set = kind == "tcolorbox" and TCOLORBOX_SETS[name]
      if set == "all" then
        loads["tcolorbox:*"] = true
      end
      for _, member in ipairs(type(set) == "table" and set or {name}) do
        loads[kind .. ":" .. member] = true
      end
    end
    for _, path in ipairs(document.files) do
      local text = uncommented(originals[path])
      for list in text:gmatch("\\usetikzlibrary%s*{([^}]*)}") do
        for _, name in ipairs(keys.items(list)) do
          library("tikz", name)
        end
      end
      for list in text:gmatch("\\tcbuselibrary%s*{([^}]*)}") do
        for _, name in ipairs(keys.items(list)) do
          library("tcolorbox", name)
        end
      end
      for list in text:gmatch("\\usepackage%s*%[([^%]]*)%]%s*{tcolorbox}") do
        for _, name in ipairs(keys.items(list)) do
          library("tcolorbox", name)
        end
      end
    end
    -- The tree holds the release under the names scholia and scholia-*, so the
    -- closure does not read the files of these names.
    local seeds = {}
    for load in pairs(loads) do
      if not load:match("^package:scholia$") and not load:match("^package:scholia%-") then
        seeds[load] = true
      end
    end
    for load in pairs(closure.expand(seeds)) do
      loads[load] = true
    end
    for _, line in ipairs(replacement_lines(data, document.texts, document.defined)) do
      loads["package:" .. line:match("{(.-)}")] = true
    end
    return loads
  end
  -- The option lists of tcolorbox in a text: the optional argument of the
  -- environment tcolorbox and of \tcbox, the argument of \tcbset, the last
  -- argument of \newtcolorbox, \NewTColorBox and their kin and of
  -- \tcolorboxenvironment, and the value of the keys engine/tcolorbox and box
  -- options. The result tells whether a position stands at the top level of one.
  local TCB_LAST = {newtcolorbox = "o m o o m", renewtcolorbox = "o m o o m", newtcbox = "o m o o m",
    renewtcbox = "o m o o m", NewTColorBox = "o m m m", RenewTColorBox = "o m m m",
    ProvideTColorBox = "o m m m", DeclareTColorBox = "o m m m", NewTCBox = "o m m m",
    RenewTCBox = "o m m m", ProvideTCBox = "o m m m", DeclareTCBox = "o m m m",
    tcolorboxenvironment = "m m", tcbset = "m", tcbsetforeverylayer = "m", tcbox = "o"}
  local function tcolorbox_top_level(text)
    local groups = {}
    local tokens = scanner.tokenize(text, {verbatim = options.verbatim})
    for k, token in ipairs(tokens) do
      if token.kind == "cs" and TCB_LAST[token.name] then
        local args = scanner.arguments(tokens, k, TCB_LAST[token.name])
        local last = args[#args]
        if last and last.present ~= false and last.inner_first and last.inner_first ~= last.first then
          groups[#groups + 1] = {last.inner_first, last.inner_last}
        end
      elseif token.kind == "cs" and token.name == "begin" then
        local args = scanner.arguments(tokens, k, "m o")
        if scanner.value(text, args[1]) == "tcolorbox" and args[2].present ~= false and args[2].inner_first then
          groups[#groups + 1] = {args[2].inner_first, args[2].inner_last}
        end
      end
    end
    for _, key in ipairs({"engine/tcolorbox", "box options"}) do
      for value in text:gmatch(key .. "%s*=%s*(){") do
        local close = select(2, text:find("^%b{}", value))
        if close then
          groups[#groups + 1] = {value + 1, close - 1}
        end
      end
    end
    return function(position)
      for _, group in ipairs(groups) do
        if position >= group[1] and position <= group[2] then
          local depth = 0
          for c in text:sub(group[1], position - 1):gmatch("[{}]") do
            depth = depth + (c == "{" and 1 or -1)
          end
          if depth == 0 then
            return true
          end
        end
      end
      return false
    end
  end
  local function provided(entry, loads)
    if entry.name:find("^the tcolorbox library") and loads["tcolorbox:*"] then
      return true
    end
    local own = entry.line:match("\\usepackage%s*%b[]%s*{(.-)}") or entry.line:match("{(.-)}")
    local kind = entry.line:match("^\\usetikzlibrary") and "tikz" or entry.line:match("^\\tcbuselibrary") and "tcolorbox"
      or "package"
    if loads[kind .. ":" .. own] then
      return true
    end
    for _, set in ipairs(entry.provided) do
      local all = true
      for _, load in ipairs(set) do
        all = all and loads[load] == true
      end
      if all then
        return true
      end
    end
    return false
  end
  local provision_sites = {}
  for _, document in ipairs(documents) do
    if document.unresolved == 0 then
      local loads = migrated_loads(document)
      local commands, environments = document.commands, document.environments
      local reported_lines = {}
      for _, entry in ipairs(data.reports.provisions) do
        local skipped = false
        for _, class in ipairs(entry.skipped or {}) do
          skipped = skipped or document.class == class
        end
        if not skipped and not reported_lines[entry.line] and not provided(entry, loads) then
          local wanted_commands, wanted_environments = {}, {}
          for _, name in ipairs(entry.commands or {}) do
            wanted_commands[name] = not commands[name]
          end
          for _, name in ipairs(entry.environments or {}) do
            wanted_environments[name] = not environments[name]
          end
          local found
          for _, path in ipairs(document.files) do
            local text = originals[path]
            local tokens = scanner.tokenize(text, {verbatim = options.verbatim})
            for k, token in ipairs(tokens) do
              if found then
                break
              end
              if token.kind == "cs" and wanted_commands[token.name] then
                found = {path = path, text = text, position = token.first, use = "\\" .. token.name}
              elseif token.kind == "cs" and token.name == "begin" then
                local args = scanner.arguments(tokens, k, "m o")
                local name = scanner.value(text, args[1]) or ""
                local list_options = keys.trim(scanner.value(text, args[2]) or "")
                if wanted_environments[name] then
                  found = {path = path, text = text, position = token.first, use = "the environment " .. name}
                elseif entry.list_keys and LISTS[name] and not (name == "enumerate" and document.class == "beamer")
                  and list_options ~= "" and list_options:sub(1, 1) ~= "<" then
                  local keyed = list_options:find("=", 1, true) ~= nil
                  for _, item in ipairs(keys.items(list_options)) do
                    keyed = keyed or LIST_WORDS[item] == true
                  end
                  if keyed then
                    found = {path = path, text = text, position = token.first, use = "the list " .. name .. " with keys"}
                  end
                end
              end
            end
            local plain = uncommented(text)
            local in_tcolorbox
            for _, pattern in ipairs(entry.patterns or {}) do
              local init = 1
              while not found do
                local first, last = plain:find(pattern, init)
                if not first then
                  break
                end
                in_tcolorbox = in_tcolorbox or tcolorbox_top_level(plain)
                if not in_tcolorbox(first) then
                  found = {path = path, text = text, position = first,
                    use = "the text \"" .. keys.trim(plain:sub(first, last)) .. "\""}
                end
                init = last + 1
              end
            end
            if found then
              break
            end
          end
          if found then
            reported_lines[entry.line] = true
            local key = found.path .. "#" .. found.position .. "#" .. entry.line
            if not provision_sites[key] then
              provision_sites[key] = true
              add(found.path, found.text, found.position, found.use .. " needs " .. entry.line
                .. ", which the former package loaded")
            end
          end
        end
      end
    end
  end

  -- The uses of the names without known use of the deletion registry: a command
  -- by its call, an environment by its \begin, a counter by the first argument
  -- of a command of data.counters. The other names of the registry, keys,
  -- styles and colours, stand in arguments as text that the scanner cannot tell
  -- from a use. A command or a counter of the namespace scholia@, internal to
  -- the former package, gets the same report, since the release defines none. A name that a file of the document defines,
  -- or that the option keep keeps, gets no report; a use in a file that several
  -- documents read gets one report. The commands of the field undefined of
  -- the inventory, which no package of the release defines, get the same report
  -- with the step of the migration guide that replaces them.
  local deleted_commands, deleted_environments = {}, {}
  for _, group in ipairs(data.deleted.no_known_use) do
    for _, name in ipairs(group.names) do
      local command = name:match("^\\([%a@]+)$")
      if command then
        deleted_commands[command] = true
      else
        deleted_environments[name] = true
      end
    end
  end
  local undefined_steps = {}
  for _, spec in ipairs(data.inventory) do
    for _, row in ipairs(spec.rows) do
      for _, name in ipairs(row.undefined and row.undefined.names or {}) do
        undefined_steps[name:match("^\\([%a@]+)$")] = row.undefined.step
      end
    end
  end
  -- A project definition of a name that a package loaded by the migrated document
  -- defines, which stops its build. A command of a role, such as the mark
  -- \hintmark of the role hint, also takes another name from a key of its role.
  local ROLE_KEYS = {mark = "mark name", box = "block name", tag = "tag name", badge = "badge name"}
  local function collision(text, tokens, k, kept_names, loads)
    local definer = tokens[k].name
    local spec = definer == "def" and "m" or ENVIRONMENT_DEFINERS[definer] and "s o m" or "s m"
    local args = scanner.arguments(tokens, k, spec)
    local value = keys.trim(scanner.value(text, args[#args]) or "")
    local name = ENVIRONMENT_DEFINERS[definer] and value or value:match("^\\(%a+)$")
    if not name or not release_names[name] or (kept_names and kept_names[name]) then
      return nil
    end
    local loaded = false
    for _, package in ipairs(release_names[name].packages) do
      loaded = loaded or loads["package:" .. package] == true
    end
    for _, load in ipairs(release_names[name].via) do
      loaded = loaded and not loads[load]
    end
    if not loaded then
      return nil
    end
    -- The release creates the commands of a role at \begin{document}, so any
    -- definition of such a name in the preamble stops the build.
    local role_key
    for ending, key in pairs(ROLE_KEYS) do
      local stem = name:sub(1, #name - #ending)
      if name:sub(-#ending) == ending and release_names[stem .. "tag"] then
        role_key = "the key " .. stem .. "/" .. key .. " of the setup of " .. release_names[stem .. "tag"].packages[1]
      end
    end
    local shown = ENVIRONMENT_DEFINERS[definer] and ("the environment " .. name) or ("\\" .. name)
    local message = shown .. " is defined here and by a package of the release, so "
      .. ((STOPPERS[definer] or role_key) and "the build of the migrated document stops"
        or "one definition replaces the other")
      .. "; rename the project definition"
    if role_key then
      message = message .. ", or rename the command of the release with " .. role_key
    end
    return message
  end
  local counter_commands = {}
  for _, name in ipairs(data.counters.commands) do
    counter_commands[name] = true
  end
  local reported = {}
  for _, document in ipairs(documents) do
    local scans = {}
    local commands, environments, counters = document.commands, document.environments, document.counters
    local loads = migrated_loads(document)
    for _, path in ipairs(document.files) do
      scans[path] = scanner.tokenize(originals[path], {verbatim = options.verbatim})
    end
    for _, path in ipairs(document.files) do
      local text, tokens = originals[path], scans[path]
      for k, token in ipairs(tokens) do
        local message, undefined
        local free = token.kind == "cs" and not commands[token.name]
          and not (kept[path] and kept[path][token.name])
        if free and deleted_commands[token.name] then
          message = "\\" .. token.name .. " is deleted"
        elseif free and counter_commands[token.name] then
          local counter = keys.trim(scanner.value(text, scanner.arguments(tokens, k, "m")[1]) or "")
          if not counters[counter] and not data.counters.renamed[counter] then
            if deleted_environments[counter] then
              message = "the counter " .. counter .. " is deleted"
            elseif counter:find("^scholia@") then
              message = "the counter " .. counter .. " is internal to the former package"
            end
          end
        elseif free and token.name:find("^thescholia@") and data.counters.renamed[token.name:sub(4)] then
          undefined = "\\" .. token.name .. " prints the former counter " .. token.name:sub(4) .. ", which no package"
            .. " defines anymore; \\arabic{" .. data.counters.renamed[token.name:sub(4)] .. "} prints its replacement"
        elseif free and token.name:find("^scholia@") then
          message = "\\" .. token.name .. " is internal to the former package"
        elseif free and undefined_steps[token.name] then
          undefined = "\\" .. token.name .. " is no longer defined by any package; step "
            .. undefined_steps[token.name] .. " of the migration guide gives its replacement"
        elseif token.kind == "cs" and token.name == "begin" then
          local name = scanner.value(text, scanner.arguments(tokens, k, "m")[1])
          if name and deleted_environments[name] and not environments[name] then
            message = "the environment " .. name .. " is deleted"
          end
        elseif token.kind == "cs" and not RENEWERS[token.name]
          and (COMMAND_DEFINERS[token.name] or ENVIRONMENT_DEFINERS[token.name]) then
          undefined = collision(text, tokens, k, kept[path], loads)
        end
        if (message or undefined) and not reported[path .. "#" .. token.first] then
          reported[path .. "#" .. token.first] = true
          add(path, text, token.first, undefined or message .. "; no package defines it anymore, so the preamble"
            .. " defines a replacement, as step 3 of the migration guide states")
        end
      end
    end
  end

  -- The diff, or the written files.
  local changed = false
  for _, path in ipairs(order) do
    local new = results[path].text
    if new ~= originals[path] then
      changed = true
      if options.write then
        local file = assert(io.open(path, "wb"))
        file:write(new)
        file:close()
      else
        out:write(edits.diff(path, originals[path], new))
      end
    end
  end
  for _, line in ipairs(report) do
    err:write(line .. "\n")
  end
  if action then
    return 2
  end
  if changed and not options.write then
    return 1
  end
  return 0
end

return cli
