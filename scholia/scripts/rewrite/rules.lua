-- scholia/scripts/rewrite/rules.lua
-- The rules of the rewrite script. A rule reads one former command or one
-- former environment with its arguments, and writes its replacement. Most rules
-- are templates that the data file states in the field rewrite of a row; a few
-- are named transformations of this module. The title syntax of the forms of the
-- former roles is generated from the list data.forms.roles.
--
-- A template holds:
--   command or environment  the former name, without backslash
--   spec                    the arguments of the former name, by ltcmd letters
--   to                      the new environment, for an environment
--   output                  the replacement of a command; #keys stands for the
--                           key list in brackets, #n for the content of argument n
--   keys                    the keys of the replacement, in order:
--                             a key with #n, dropped when argument n is absent or empty;
--                             #n alone, the items of argument n as they stand;
--                             @tcolorbox:#n, the former tcolorbox options of argument n;
--                             @card:#n, the former keys of a card in argument n
--   values                  for a key of an argument #n that passes unchanged,
--                           a map from each former value to its new value
--   keep_if_keys            n: a call whose argument n already holds a list of
--                           new keys stays unchanged, so a second run changes nothing
--   handler                 the name of a transformation of this module instead

local scanner = require("rewrite.scanner")
local edits = require("rewrite.edits")

local rules = {}

local function trim(text)
  return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- The items of a key list, split at the commas outside braces.
function rules.items(text)
  local items, depth, start = {}, 0, 1
  for i = 1, #text do
    local c = text:sub(i, i)
    if c == "{" then
      depth = depth + 1
    elseif c == "}" then
      depth = depth - 1
    elseif c == "," and depth == 0 then
      items[#items + 1] = trim(text:sub(start, i - 1))
      start = i + 1
    end
  end
  items[#items + 1] = trim(text:sub(start))
  local result = {}
  for _, item in ipairs(items) do
    if item ~= "" then
      result[#result + 1] = item
    end
  end
  return result
end

local function key_of(item)
  return trim(item:match("^([^=]*)") or item)
end

local function value_of(item)
  local value = item:match("^[^=]*=(.*)$")
  if not value then
    return nil
  end
  value = trim(value)
  return value:match("^{(.*)}$") or value
end

-- Whether a text is a list of the new keys of a form, so that its call is already migrated.
local function is_new_keys(text, known)
  local items = rules.items(text)
  if #items == 0 then
    return false
  end
  for _, item in ipairs(items) do
    local key = key_of(item)
    if not known[key] and not key:match("^engine/") then
      return false
    end
  end
  return true
end

-- The name and the colour of a former icon file; nil when the file has no name.
function rules.icon(data, file)
  local stem = trim(file):gsub("%.pdf$", "")
  local renamed = data.icons.renamed[stem]
  if renamed then
    return renamed.name, renamed.color or data.icons.colors[renamed.name]
  end
  if data.icons.registered[stem] then
    return stem, data.icons.colors[stem]
  end
  return nil
end

-- The former tcolorbox options of a form, as new keys: centered becomes
-- title align=center, box icon becomes icon with a name, colour keys that all
-- restate one base colour become color, and the other keys go into the engine
-- group engine/tcolorbox. The second result is nil when the text is not a list
-- of options.
local function tcolorbox_keys(data, text, notes, position)
  local keys, engine, colours = {}, {}, {}
  for _, item in ipairs(rules.items(text)) do
    local key = key_of(item)
    if not item:find("=", 1, true) and not item:match("^[%a ]+$") then
      return keys, nil
    end
    if key == "centered" then
      keys[#keys + 1] = "title align=center"
    elseif key == "box icon" then
      local name = rules.icon(data, value_of(item) or "")
      if name then
        keys[#keys + 1] = "icon=" .. name
      else
        notes[#notes + 1] = {position = position, message = "the icon file " .. tostring(value_of(item))
          .. " has no name; declare one with \\semeiaDeclareIcon"}
      end
    elseif key:match("^col") then
      colours[#colours + 1] = item
    else
      engine[#engine + 1] = item
    end
  end
  local base
  for _, item in ipairs(colours) do
    local colour = (value_of(item) or ""):match("^([%w%-]+)")
    if base == nil then
      base = colour
    elseif colour ~= base then
      base = false
    end
  end
  if base then
    keys[#keys + 1] = "color=" .. base
  else
    for _, item in ipairs(colours) do
      engine[#engine + 1] = item
    end
  end
  if #engine > 0 then
    keys[#keys + 1] = "engine/tcolorbox={" .. table.concat(engine, ", ") .. "}"
  end
  return keys, true
end

local function card_keys(text, notes, position)
  local keys = {}
  for _, item in ipairs(rules.items(text)) do
    if key_of(item) == "title" then
      keys[#keys + 1] = "title={" .. (value_of(item) or "") .. "}"
    else
      notes[#notes + 1] = {position = position, message = "the card key " .. key_of(item) .. " has no replacement"}
    end
  end
  return keys
end

-- The keys of a template, from the values of its arguments.
local function compose(data, template, values, notes, position)
  local keys = {}
  for _, entry in ipairs(template.keys or {}) do
    local kind, n = entry:match("^@(%a+):#(%d)$")
    if kind then
      local value = values[tonumber(n)]
      if value and trim(value) ~= "" then
        if kind == "tcolorbox" then
          local mapped, ok = tcolorbox_keys(data, value, notes, position)
          if not ok then
            return nil
          end
          for _, key in ipairs(mapped) do
            keys[#keys + 1] = key
          end
        elseif kind == "card" then
          for _, key in ipairs(card_keys(value, notes, position)) do
            keys[#keys + 1] = key
          end
        end
      end
    elseif entry:match("^#%d$") then
      local value = values[tonumber(entry:sub(2))]
      if value then
        for _, item in ipairs(rules.items(value)) do
          local map = template.values and template.values[key_of(item)]
          local replaced = map and map[value_of(item) or ""]
          keys[#keys + 1] = replaced and (key_of(item) .. "=" .. replaced) or item
        end
      end
    else
      local missing = false
      local key = entry:gsub("#(%d)", function(n)
        local value = values[tonumber(n)]
        if not value or trim(value) == "" then
          missing = true
          return ""
        end
        return value
      end)
      if not missing then
        keys[#keys + 1] = key
      end
    end
  end
  return keys
end

local function bracket(keys)
  if #keys == 0 then
    return ""
  end
  return "[" .. table.concat(keys, ", ") .. "]"
end

-- The templates of the forms of the former roles: a block took [<title>][<options>],
-- and a mark [<options>]{<title>}; both take one key list now.
local function form_templates(data)
  local templates = {}
  for _, role in ipairs(data.forms.roles) do
    templates[#templates + 1] = {environment = role .. "box", spec = "o o", to = role .. "box",
      keys = {"title={#1}", "@tcolorbox:#2"}, keep_if_keys = 1, form = true}
    templates[#templates + 1] = {command = role .. "mark", spec = "o m", output = "\\" .. role .. "mark#keys",
      keys = {"@tcolorbox:#1", "title={#2}"}, keep_if_keys = 1, requires = 2, form = true}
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
  local known = {}
  for _, key in ipairs(data.forms.keys) do
    known[key] = true
  end
  return {commands = commands, environments = environments, known = known}
end

-- The named transformations: each returns the replacement text, or nil to leave the call.
local handlers = {}

-- \scholiaicon[<keys>]{<file>}: the icon raised by the former offset, at the former
-- height, in the colour of the former file.
handlers.icon = function(data, values, notes, position)
  local file = values[2]
  if not file or file:find("#", 1, true) or file:find("\\", 1, true) then
    notes[#notes + 1] = {position = position, message = "the file of \\scholiaicon is not a file name; the call stays"}
    return nil
  end
  local name, colour = rules.icon(data, file)
  if not name then
    notes[#notes + 1] = {position = position, message = "the icon file " .. file
      .. " has no name; declare one with \\semeiaDeclareIcon"}
    return nil
  end
  local height, raise = "1.1em", "-0.15em"
  for _, item in ipairs(rules.items(values[1] or "")) do
    local key, value = key_of(item), value_of(item)
    if key == "height" then
      height = value
    elseif key == "raise" then
      raise = value
    elseif key == "color" then
      colour = value
    else
      notes[#notes + 1] = {position = position, message = "the icon key " .. key .. " has no replacement"}
    end
  end
  local keys = {"height=" .. height}
  if colour then
    keys[#keys + 1] = "color={" .. colour .. "}"
  end
  return "\\raisebox{" .. raise .. "}{\\semeiaicon[" .. table.concat(keys, ", ") .. "]{" .. name .. "}}"
end

-- \semeiaDeclareIcon{<name>}{semeia/icons/<icon>.pdf}: the file name of the icon set.
handlers["icon-path"] = function(_, values)
  local icon = (values[2] or ""):match("^semeia/icons/([%w%-]+)%.pdf$")
  if not icon or not values[1] then
    return nil
  end
  return "\\semeiaDeclareIcon{" .. values[1] .. "}{semeia-icon-" .. icon .. ".pdf}"
end

-- Applies a template or a handler to the call that starts at tokens[k]; returns
-- the edit and the index after the call, or nil.
local function apply(data, index, text, tokens, k, template, notes, environment_name)
  local position = tokens[k].first
  if template.duplicate then
    if not template.target then
      notes[#notes + 1] = {position = position, message = "\\" .. template.command .. " duplicates "
        .. template.duplicate .. ", which has no replacement"}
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
  if template.keep_if_keys then
    local value = values[template.keep_if_keys]
    if value and is_new_keys(value, index.known) then
      return nil
    end
  end
  if template.requires and not values[template.requires] then
    notes[#notes + 1] = {position = position, message = "\\" .. template.command
      .. " has no argument " .. template.requires .. "; the call stays"}
    return nil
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
  local replacement
  if template.handler then
    replacement = handlers[template.handler](data, values, notes, position, text, args)
    if not replacement then
      return nil
    end
  else
    local keys = compose(data, template, values, notes, position)
    if not keys then
      notes[#notes + 1] = {position = position, message = "the optional argument of " .. (environment_name
        and ("\\begin{" .. environment_name .. "}") or ("\\" .. template.command)) .. " is not a list of options; the call stays"}
      return nil
    end
    if environment_name then
      replacement = "\\begin{" .. template.to .. "}" .. bracket(keys)
    else
      replacement = template.output:gsub("#keys", (bracket(keys):gsub("%%", "%%%%"))):gsub("#(%d)", function(n)
        return values[tonumber(n)] or ""
      end)
    end
  end
  if replacement == text:sub(position, last) then
    return nil
  end
  return {first = position, last = last, text = replacement}, after
end

-- Rewrites a text by the rules of the data file. The result holds text, the
-- rewritten text, edits, the list of edits, and notes, the calls that the rules
-- leave with their reason.
function rules.rewrite(text, data, options)
  options = options or {}
  local index = rules.index(data)
  local tokens, scan_notes = scanner.tokenize(text, {verbatim = options.verbatim})
  local notes = {}
  for _, note in ipairs(scan_notes) do
    notes[#notes + 1] = note
  end
  local list = {}
  local stack = {}
  local k = 1
  while k <= #tokens do
    local token = tokens[k]
    local handled = false
    if token.kind == "cs" and (token.name == "begin" or token.name == "end") then
      local args = scanner.arguments(tokens, k, "m")
      local name = args[1].present and scanner.value(text, args[1])
      if name and token.name == "begin" then
        local template = index.environments[name]
        local edit, after
        if template then
          edit, after = apply(data, index, text, tokens, k, template, notes, name)
        end
        stack[#stack + 1] = {name = name, to = edit and template.to}
        if edit then
          list[#list + 1] = edit
          k = after
          handled = true
        end
      elseif name then
        for s = #stack, 1, -1 do
          if stack[s].name == name then
            local open = table.remove(stack, s)
            if open.to and open.to ~= name then
              list[#list + 1] = {first = args[1].inner_first, last = args[1].inner_last, text = open.to}
            end
            break
          end
        end
      end
    elseif token.kind == "cs" and index.commands[token.name] then
      local edit, after = apply(data, index, text, tokens, k, index.commands[token.name], notes)
      if edit then
        list[#list + 1] = edit
        k = after
        handled = true
      end
    end
    if not handled then
      k = k + 1
    end
  end
  return {text = edits.apply(text, list), edits = list, notes = notes}
end

return rules
