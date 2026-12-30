-- scholia/scripts/rewrite/cli.lua
-- The command scholia-rewrite: it rewrites the files of each document that its
-- arguments name, from the single package scholia of a commit from 8128c09 to
-- 4121fd4 to the four packages, and reports each call that it leaves or changes
-- with a loss, each call of a deleted name, and each call of a command that
-- no package of the release defines.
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

-- The commands and the environments that a file defines, as two sets of names.
-- An item of \paideiaDeclareItem is both a command and an environment.
local function defined_names(text, tokens)
  local command_definers = {newcommand = true, renewcommand = true, providecommand = true, def = true,
    NewDocumentCommand = true, RenewDocumentCommand = true, ProvideDocumentCommand = true, DeclareDocumentCommand = true}
  local environment_definers = {newenvironment = true, renewenvironment = true, NewDocumentEnvironment = true,
    RenewDocumentEnvironment = true, ProvideDocumentEnvironment = true, DeclareDocumentEnvironment = true,
    newtcolorbox = true, renewtcolorbox = true, NewTColorBox = true, RenewTColorBox = true,
    ProvideTColorBox = true, DeclareTColorBox = true}
  local commands, environments = {}, {}
  for k, token in ipairs(tokens) do
    if token.kind == "cs" and command_definers[token.name] then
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
  return commands, environments
end

-- The packages of the loading lines that replace the former package in a document,
-- from the new names that its rewritten files use.
local function replacement_lines(data, texts)
  local used = {}
  for _, text in ipairs(texts) do
    for _, token in ipairs(scanner.tokenize(text)) do
      if token.kind == "cs" then
        used[token.name] = true
      end
    end
    for name in text:gmatch("\\begin%s*{([%a@*]+)}") do
      used[name] = true
    end
  end
  local lines = {}
  local paideia = false
  for _, entry in ipairs(data.reports.loading) do
    for _, name in ipairs(entry.names) do
      if used[name] then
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
    local context = {}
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

  -- The reports of each document: fancyhdr without its package, which only a
  -- document whose loads all resolve can tell, and the loading lines of the
  -- former package, once per line with the packages of every document that
  -- reads it.
  local sites, site_order = {}, {}
  for _, document in ipairs(documents) do
    local fancy = {}
    for _, name in ipairs(data.reports.fancyhdr) do
      fancy[name] = true
    end
    if document.class ~= "exam" then
      for _, name in ipairs(data.reports.page_style) do
        fancy[name] = true
      end
    end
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
          if (name == "pagestyle" or name == "thispagestyle") then
            local args = scanner.arguments(tokens, k, "m")
            if scanner.value(text, args[1]) == "fancy" then
              name = "fancy page style"
            end
          end
          if (fancy[name] or name == "fancy page style") and not document.packages.fancyhdr and document.unresolved == 0 then
            add(path, text, token.first, "\\" .. token.name .. " needs \\usepackage{fancyhdr}, which the former package loaded")
          elseif (name == "usepackage" or name == "RequirePackage") then
            local args = scanner.arguments(tokens, k, "o m")
            for item in (scanner.value(text, args[2]) or ""):gmatch("[^,]+") do
              local loaded = keys.trim(item)
              local option_list = scanner.value(text, args[1]) or ""
              if base(loaded) == "scholia" and (loaded ~= "scholia" or keys.trim(option_list) ~= "" or not migrated) then
                local lines = replacement_lines(data, document.texts)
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

  -- The uses of the names without known use of the deletion registry: a command
  -- by its call, an environment by its \begin. The other names of the registry,
  -- keys, styles, colours and counters, stand in arguments as text that the
  -- scanner cannot tell from a use. A name that a file of the document defines,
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
  local reported = {}
  for _, document in ipairs(documents) do
    local scans, commands, environments = {}, {}, {}
    for _, path in ipairs(document.files) do
      local text = originals[path]
      local tokens = scanner.tokenize(text, {verbatim = options.verbatim})
      scans[path] = tokens
      local file_commands, file_environments = defined_names(text, tokens)
      for name in pairs(file_commands) do
        commands[name] = true
      end
      for name in pairs(file_environments) do
        environments[name] = true
      end
    end
    for _, path in ipairs(document.files) do
      local text, tokens = originals[path], scans[path]
      for k, token in ipairs(tokens) do
        local message, undefined
        local free = token.kind == "cs" and not commands[token.name]
          and not (kept[path] and kept[path][token.name])
        if free and deleted_commands[token.name] then
          message = "\\" .. token.name .. " is deleted"
        elseif free and undefined_steps[token.name] then
          undefined = "\\" .. token.name .. " is no longer defined by any package; step "
            .. undefined_steps[token.name] .. " of the migration guide gives its replacement"
        elseif token.kind == "cs" and token.name == "begin" then
          local name = scanner.value(text, scanner.arguments(tokens, k, "m")[1])
          if name and deleted_environments[name] and not environments[name] then
            message = "the environment " .. name .. " is deleted"
          end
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
