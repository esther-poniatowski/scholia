-- scholia/scripts/rewrite/rules.lua
-- The engine of the rewrite script. A rule reads one former command or one
-- former environment with its arguments, and writes its replacement. Most rules
-- are templates that the data file states in the field rewrite of a row; the
-- others name a transformation of rewrite/handlers.lua. The title syntax of the
-- forms of the former roles is generated from the list data.forms.roles.
--
-- A template holds:
--   command or environment  the former name, without backslash
--   spec                    the arguments of the former name, by ltcmd letters
--   to                      the new environment, for an environment
--   args                    the mandatory arguments after the key list of the new
--                           environment, with #n for the content of argument n
--   finish                  the replacement of the \end of the environment, with #n
--   output                  the replacement of a command; #keys stands for the
--                           key list in brackets, #n for the content of argument n
--   keys                    the keys of the replacement, in order:
--                             a key with #n, dropped when argument n is absent or empty;
--                             <key>@if#n, the key when argument n is not empty;
--                             #n alone, the items of argument n as they stand;
--                             @tcolorbox:#n, the former tcolorbox options of argument n;
--                             @card:#n, the former keys of a card in argument n
--   values                  for a key of an argument #n that passes unchanged,
--                           a map from each former value to its new value
--   arg_values              for an argument n, a map from each former value to its
--                           new value, or the name of a map of the data file
--   keep_if_keys            n: a call whose argument n already holds a list of
--                           new keys stays unchanged, so a second run changes nothing
--   requires                n: a call without argument n stays, with a note
--   groups                  true: a mandatory argument counts only in braces
--   star                    a note for a call without its star, which stays
--   lossy                   notes for a call whose argument n is not empty: {{arg, message}}
--   handler                 the name of a transformation of rewrite/handlers.lua

local scanner = require("rewrite.scanner")
local edits = require("rewrite.edits")
local keys = require("rewrite.keys")
local handlers = require("rewrite.handlers")

local rules = {}

rules.items = keys.items

local function blank(value)
  return value == nil or keys.trim(value) == ""
end

-- Whether a text is a list of the new keys of a form, so that its call is already migrated.
local function is_new_keys(text, known)
  local items = keys.items(text)
  if #items == 0 then
    return false
  end
  for _, item in ipairs(items) do
    local key = keys.key(item)
    if not known[key] and not key:match("^engine/") then
      return false
    end
  end
  return true
end

-- The former tcolorbox options of a form, as new keys: centered becomes
-- title align=center, box icon becomes icon with a name, colour keys that all
-- restate one base colour become color, and the other keys go into the engine
-- group engine/tcolorbox. The second result is nil when the text is not a list
-- of options.
local function tcolorbox_keys(data, text, note)
  local list, engine, colours = {}, {}, {}
  for _, item in ipairs(keys.items(text)) do
    local key = keys.key(item)
    local key_part = item:match("^([^=]*)=")
    if not ((key_part and key_part:match("^%s*%a[%a%s%-/]*$")) or item:match("^[%a ]+$")) then
      return list, nil
    end
    if key == "centered" then
      list[#list + 1] = "title align=center"
    elseif key == "box icon" then
      local file = keys.value(item) or ""
      local name, colour = keys.icon(data, file)
      if name then
        list[#list + 1] = "icon=" .. name
        if colour then
          note("the icon file " .. file .. " drew the colour " .. colour .. "; the block draws its icon in the colour of its role")
        end
      else
        note("the icon file " .. tostring(keys.value(item)) .. " has no name; declare one with \\semeiaDeclareIcon")
      end
    elseif key:match("^col") then
      colours[#colours + 1] = item
    else
      engine[#engine + 1] = item
    end
  end
  local base
  for _, item in ipairs(colours) do
    local colour = (keys.value(item) or ""):match("^([%w%-]+)")
    if base == nil then
      base = colour
    elseif colour ~= base then
      base = false
    end
  end
  if base then
    list[#list + 1] = "color=" .. base
  else
    for _, item in ipairs(colours) do
      engine[#engine + 1] = item
    end
  end
  if #engine > 0 then
    list[#list + 1] = "engine/tcolorbox={" .. table.concat(engine, ", ") .. "}"
  end
  return list, true
end

local function card_keys(text, note)
  local list = {}
  for _, item in ipairs(keys.items(text)) do
    if keys.key(item) == "title" then
      list[#list + 1] = "title={" .. (keys.value(item) or "") .. "}"
    else
      note("the card key " .. keys.key(item) .. " has no replacement")
    end
  end
  return list
end

-- The keys of a template, from the values of its arguments; nil when an
-- argument of former options is not a list of options.
local function compose(data, template, values, note)
  local list = {}
  for _, entry in ipairs(template.keys or {}) do
    local kind, n = entry:match("^@(%a+):#(%d)$")
    local literal, condition = entry:match("^(.-)@if#(%d)$")
    if kind then
      local value = values[tonumber(n)]
      if not blank(value) then
        if kind == "tcolorbox" then
          local mapped, ok = tcolorbox_keys(data, value, note)
          if not ok then
            return nil
          end
          for _, key in ipairs(mapped) do
            list[#list + 1] = key
          end
        elseif kind == "card" then
          for _, key in ipairs(card_keys(value, note)) do
            list[#list + 1] = key
          end
        end
      end
    elseif literal then
      if not blank(values[tonumber(condition)]) then
        list[#list + 1] = literal
      end
    elseif entry:match("^#%d$") then
      local value = values[tonumber(entry:sub(2))]
      if value then
        for _, item in ipairs(keys.items(value)) do
          local map = template.values and template.values[keys.key(item)]
          local replaced = map and map[keys.value(item) or ""]
          list[#list + 1] = replaced and (keys.key(item) .. "=" .. replaced) or item
        end
      end
    else
      local missing = false
      local key = entry:gsub("#(%d)", function(digit)
        local value = values[tonumber(digit)]
        if blank(value) then
          missing = true
          return ""
        end
        return keys.trim(value)
      end)
      if not missing then
        list[#list + 1] = key
      end
    end
  end
  return list
end

local function expand(template_text, values)
  return (template_text:gsub("#(%d)", function(digit)
    return values[tonumber(digit)] or ""
  end))
end

-- The templates of the forms of the former roles: a block took [<title>][<options>],
-- and a mark [<options>]{<title>}; a block of title_blocks took [<title>] alone;
-- each takes one key list now.
local function form_templates(data)
  local templates = {}
  for _, role in ipairs(data.forms.roles) do
    templates[#templates + 1] = {environment = role .. "box", spec = "o o", to = role .. "box",
      keys = {"title={#1}", "@tcolorbox:#2"}, keep_if_keys = 1}
    templates[#templates + 1] = {command = role .. "mark", spec = "o m", output = "\\" .. role .. "mark#keys",
      keys = {"@tcolorbox:#1", "title={#2}"}, keep_if_keys = 1, requires = 2, groups = true}
  end
  for _, role in ipairs(data.forms.title_blocks) do
    templates[#templates + 1] = {environment = role .. "box", spec = "o", to = role .. "box",
      keys = {"title={#1}"}, keep_if_keys = 1}
  end
  return templates
end

-- Indexes the templates of the data file by former command and environment.
function rules.index(data)
  local commands, environments = {}, {}
  local function add(template)
    if template.environment then
      environments[template.environment] = template
    else
      commands[template.command] = template
    end
  end
  for _, spec in ipairs(data.inventory) do
    for _, row in ipairs(spec.rows) do
      for _, template in ipairs(row.rewrite or {}) do
        add(template)
      end
    end
  end
  for _, template in ipairs(form_templates(data)) do
    add(template)
  end
  for _, duplicate in ipairs(data.deleted.duplicate_of) do
    local name = duplicate.name:gsub("^\\", "")
    local target = commands[duplicate.replacement:gsub("^\\", "")]
    commands[name] = {command = name, duplicate = duplicate.replacement, target = target}
  end
  commands.semeiaDeclareIcon = {command = "semeiaDeclareIcon", spec = "m m", handler = "icon-path"}
  for _, name in ipairs(data.counters.commands) do
    commands[name] = {command = name, spec = "m", handler = "counter"}
  end
  local known = {}
  for _, key in ipairs(data.forms.keys) do
    known[key] = true
  end
  return {commands = commands, environments = environments, known = known}
end

-- Applies a template or a handler to the call that starts at tokens[k]. Returns
-- the edit, the index after the call and the call, whose finish and open fields
-- a handler may set; or nil to leave the call.
local function apply(state, k, template, environment_name)
  local data, text, tokens = state.data, state.text, state.tokens
  local position = tokens[k].first
  local function note(message)
    state.notes[#state.notes + 1] = {position = position, message = message}
  end
  if template.duplicate then
    if not template.target then
      note("\\" .. template.command .. " duplicates " .. template.duplicate .. ", which has no replacement")
      return nil
    end
    template = template.target
  end
  local spec = (environment_name and "m" or "") .. (template.spec or "")
  local args, after = scanner.arguments(tokens, k, spec)
  local name_arg
  if environment_name then
    name_arg = table.remove(args, 1)
  end
  local values = {}
  for n, arg in ipairs(args) do
    values[n] = arg.present and scanner.value(text, arg) or nil
  end
  -- The former calls inside an argument are rewritten before a rule copies it.
  for n, arg in ipairs(args) do
    if values[n] then
      local nested = rules.rewrite(values[n], data, {verbatim = state.verbatim, context = state.context,
        keep = state.keep, inside_optional = arg.kind == "o"})
      for _, inner in ipairs(nested.notes) do
        inner.position = inner.position + (arg.inner_first or arg.first) - 1
        state.notes[#state.notes + 1] = inner
      end
      values[n] = nested.text
    end
  end
  for n, map in pairs(template.arg_values or {}) do
    map = type(map) == "string" and data[map] or map
    if values[n] and map[keys.trim(values[n])] then
      values[n] = map[keys.trim(values[n])]
    end
  end
  if template.keep_if_keys then
    local value = values[template.keep_if_keys]
    if value and is_new_keys(value, state.index.known) then
      return nil
    end
  end
  local name = environment_name and ("\\begin{" .. environment_name .. "}") or ("\\" .. template.command)
  -- A template with groups reads a mandatory argument only in braces: a former
  -- mark gave its title in braces, whereas a mark of the new interface may stand
  -- before its text without any argument.
  if template.groups then
    for n, arg in ipairs(args) do
      if arg.kind == "m" and arg.present and text:sub(arg.first, arg.first) ~= "{" then
        values[n] = nil
      end
    end
  end
  if template.requires and not values[template.requires] then
    note(name .. " has no argument " .. template.requires .. "; the call stays")
    return nil
  end
  local present = 0
  for letter in (template.spec or ""):gmatch("%a") do
    present = present + 1
    if letter == "m" and values[present] == nil then
      note(name .. " lacks its mandatory argument " .. present .. "; the call stays")
      return nil
    end
  end
  if template.star and not values[1] then
    note(template.star)
    return nil
  end
  for _, lossy in ipairs(template.lossy or {}) do
    if not blank(values[lossy.arg]) then
      note(lossy.message)
    end
  end
  local last = tokens[k].last
  for _, arg in ipairs(args) do
    if arg.present and arg.last > last then
      last = arg.last
    end
  end
  if name_arg and name_arg.last > last then
    last = name_arg.last
  end
  local call = {data = data, values = values, text = text, position = position, note = note,
    context = state.context, file = state.file, template = template}
  local replacement
  if template.handler then
    replacement = handlers[template.handler](call)
    if not replacement then
      return nil
    end
  else
    local list = compose(data, template, values, note)
    if not list then
      note("the optional argument of " .. name .. " is not a list of options; the call stays")
      return nil
    end
    if environment_name then
      replacement = "\\begin{" .. template.to .. "}" .. keys.bracket(list) .. expand(template.args or "", values)
      call.finish = template.finish and expand(template.finish, values) or ("\\end{" .. template.to .. "}")
    else
      replacement = expand(template.output:gsub("#keys", (keys.bracket(list):gsub("%%", "%%%%"))), values)
    end
  end
  if replacement == text:sub(position, last) then
    return nil
  end
  return {first = position, last = last, text = replacement}, after, call
end

-- Rewrites a text by the rules of the data file. The options hold verbatim, a
-- list of further verbatim environments; context, a table that the files of
-- one document share in their order; and inside_optional, true when the text is
-- the content of an optional argument; and keep, a set of former command names
-- whose calls stay unchanged. The result holds text, the rewritten text,
-- edits, the list of edits, and notes, the calls that the rules leave or change
-- with a loss, with their reason.
function rules.rewrite(text, data, options)
  options = options or {}
  local tokens, scan_notes = scanner.tokenize(text, {verbatim = options.verbatim})
  local state = {data = data, text = text, tokens = tokens, index = rules.index(data),
    notes = {}, context = options.context or {}, file = {}, verbatim = options.verbatim, keep = options.keep or {}}
  for _, note in ipairs(scan_notes) do
    state.notes[#state.notes + 1] = note
  end
  local list, stack = {}, {}
  -- An environment that a command opened: its name, its group depth, and the
  -- position of the command.
  local open
  local depth = 0
  local function close_open(at, current_depth, what)
    if not open then
      return
    end
    if current_depth == open.depth then
      list[#list + 1] = {first = at, last = at - 1, text = "\\end{" .. open.name .. "}\n"}
    else
      state.notes[#state.notes + 1] = {position = open.position, message = "the " .. open.name
        .. " opened here has no end at its group depth before " .. what .. "; close it by hand"}
    end
    open = nil
  end
  local k = 1
  while k <= #tokens do
    local token = tokens[k]
    local handled = false
    if token.kind == "open" then
      depth = token.depth
    elseif token.kind == "close" then
      depth = token.depth - 1
    elseif token.kind == "cs" and (token.name == "begin" or token.name == "end") then
      local args = scanner.arguments(tokens, k, "m")
      local name = args[1].present and scanner.value(text, args[1])
      if name and token.name == "begin" then
        local template = state.index.environments[name]
        local edit, after, call
        if template then
          edit, after, call = apply(state, k, template, name)
        end
        stack[#stack + 1] = {name = name, finish = edit and call.finish}
        if edit then
          list[#list + 1] = edit
          k = after
          handled = true
        end
      elseif name then
        if name == "document" then
          close_open(token.first, depth, "\\end{document}")
        end
        for s = #stack, 1, -1 do
          if stack[s].name == name then
            local closed = table.remove(stack, s)
            if closed.finish and closed.finish ~= text:sub(token.first, args[1].last) then
              list[#list + 1] = {first = token.first, last = args[1].last, text = closed.finish}
            end
            break
          end
        end
      end
    elseif token.kind == "cs" and state.index.commands[token.name] and not state.keep[token.name] then
      local template = state.index.commands[token.name]
      local edit, after, call = apply(state, k, template)
      if edit then
        if call.open then
          if open then
            close_open(token.first, depth, "the next " .. call.open)
            if list[#list] and list[#list].first == token.first and list[#list].last == token.first - 1 then
              edit.text = list[#list].text .. edit.text
              list[#list] = nil
            end
          end
          open = {name = call.open, depth = depth, position = token.first}
        end
        list[#list + 1] = edit
        k = after
        handled = true
      end
    end
    if not handled then
      k = k + 1
    end
  end
  if open then
    state.notes[#state.notes + 1] = {position = open.position, message = "the " .. open.name
      .. " opened here has no end in this file; close it by hand"}
  end
  -- A replacement that holds a bracket, inside an optional argument of another
  -- call, stands in braces: TeX, like the scanner, ends an optional argument at
  -- the first bracket outside braces. A replacement that opens an environment
  -- never stands in braces, since a group cannot hold the opening without the
  -- end: its span is a bracket that the scanner misread, as in $]0, +\infty[$.
  local spans = {}
  if options.inside_optional then
    spans[1] = {inner_first = 1, inner_last = #text}
  end
  for j, token in ipairs(tokens) do
    if token.kind == "cs" and token.name ~= "end" then
      local args = scanner.arguments(tokens, j, token.name == "begin" and "m o" or "o")
      local optional = args[#args]
      if optional.present then
        spans[#spans + 1] = optional
      end
    end
  end
  for _, edit in ipairs(list) do
    if edit.text:find("[%[%]]") and not edit.text:find("^\\begin%s*{") then
      for _, span in ipairs(spans) do
        if span.inner_first <= edit.first and edit.last <= span.inner_last then
          edit.text = "{" .. edit.text .. "}"
          break
        end
      end
    end
  end
  return {text = edits.apply(text, list), edits = list, notes = state.notes}
end

return rules
