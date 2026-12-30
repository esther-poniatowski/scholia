-- scholia/scripts/rewrite/handlers.lua
-- The named transformations of the rewrite script, for the rows whose rewrite a
-- template cannot state. A template of the data file names one in its field
-- handler. Each transformation receives a call:
--   data, values (the contents of the arguments, nil when absent), text,
--   position, note(message), context (shared by the files of one document),
--   file (shared by the calls of one file) and template;
-- it returns the replacement of the call, or nil to leave the call. It may set
-- call.finish, the replacement of the \end of an environment, and call.open, the
-- name of an environment that it opens and that the engine closes.

local keys = require("rewrite.keys")

local handlers = {}

local function blank(value)
  return value == nil or keys.trim(value) == ""
end

-- \scholiaicon[<keys>]{<file>}: the icon raised by the former offset, at the former
-- height, in the colour of the former file.
handlers.icon = function(call)
  local file = call.values[2]
  if not file or file:find("#", 1, true) or file:find("\\", 1, true) then
    call.note("the file of \\scholiaicon is not a file name; the call stays")
    return nil
  end
  local name, colour, two_tone = keys.icon(call.data, file)
  if not name then
    call.note("the icon file " .. file .. " has no name; declare one with \\semeiaDeclareIcon")
    return nil
  end
  if two_tone then
    call.note("the icon file " .. file .. " drew " .. two_tone .. "; the icon " .. name .. " draws one colour")
  end
  local height, raise = "1.1em", "-0.15em"
  for _, item in ipairs(keys.items(call.values[1] or "")) do
    local key, value = keys.key(item), keys.value(item)
    if key == "height" then
      height = value
    elseif key == "raise" then
      raise = value
    elseif key == "color" then
      colour = value
    else
      call.note("the icon key " .. key .. " has no replacement")
    end
  end
  local list = {"height=" .. height}
  if colour then
    list[#list + 1] = "color={" .. colour .. "}"
  end
  return "\\raisebox{" .. raise .. "}{\\semeiaicon" .. keys.bracket(list) .. "{" .. name .. "}}"
end

-- \setcounter{<counter>} and each other command whose first argument names a
-- counter: the counter of the release that replaces a former counter. The other
-- arguments follow the call and stay.
handlers.counter = function(call)
  local renamed = call.data.counters.renamed[keys.trim(call.values[1] or "")]
  if not renamed then
    return nil
  end
  return "\\" .. call.template.command .. "{" .. renamed .. "}"
end

-- \semeiaDeclareIcon{<name>}{semeia/icons/<icon>.pdf}: the file name of the icon set.
handlers["icon-path"] = function(call)
  local icon = (call.values[2] or ""):match("^semeia/icons/([%w%-]+)%.pdf$")
  if not icon or not call.values[1] then
    return nil
  end
  return "\\semeiaDeclareIcon{" .. call.values[1] .. "}{semeia-icon-" .. icon .. ".pdf}"
end

-- \<type>label{<text>}: the tag of the resource type. A text <code> - <title>
-- gives the number and the title, a code alone the number, any other text the
-- title; the star gives the key arrow.
handlers.label = function(call)
  local text = call.values[2]
  if not text then
    return nil
  end
  local list = {}
  local code, title = text:match("^%s*(%a+%d[%w%.]*)%s+%-%s+(.-)%s*$")
  if code then
    list[#list + 1] = "number=" .. code
    list[#list + 1] = "title={" .. title .. "}"
  elseif text:match("^%s*%a+%d[%w%.]*%s*$") then
    list[#list + 1] = "number=" .. keys.trim(text)
  elseif not blank(text) then
    list[#list + 1] = "title={" .. keys.trim(text) .. "}"
  end
  if call.values[1] then
    list[#list + 1] = "arrow"
  end
  return "\\paideiaresource" .. keys.bracket(list) .. "{" .. call.template.type .. "}"
end

local function resource_type(call, value)
  local type = keys.trim(value)
  return call.data.types[type] or type
end

-- \newTypedPage{<reference>}{<type>}{<chapter>}{<topic>}: a typed page, which the
-- engine closes before the next typed page or the end of the document.
handlers["typed-page"] = function(call)
  local v = call.values
  if not (v[1] and v[2] and v[3] and v[4]) then
    call.note("\\newTypedPage has fewer than four arguments; the call stays")
    return nil
  end
  local list = {"type=" .. resource_type(call, v[2]), "reference=" .. keys.trim(v[1])}
  if not blank(v[3]) then
    list[#list + 1] = "chapter={" .. v[3] .. "}"
  end
  if not blank(v[4]) then
    list[#list + 1] = "title={" .. v[4] .. "}"
  end
  call.open = "typedpage"
  return "\\begin{typedpage}" .. keys.bracket(list)
end

-- \renewcommand{\Author}{<text>}: the key of the setup that the definition set.
handlers.definition = function(call)
  local name = call.values[2] and call.values[2]:match("^%s*\\(%a+)%s*$")
  local key = name and call.template.names[name]
  if not key or call.values[3] or call.values[4] or not call.values[5] then
    return nil
  end
  return "\\paideiasetup{" .. key .. "={" .. call.values[5] .. "}}"
end

-- The declaration of a sequence once in a file, before the first of its stages
-- or of its drawings there. A second declaration of a sequence is an error,
-- whereas a second declaration of a stage replaces its keys.
local function declare(call, sequence, form)
  call.file.declared = call.file.declared or {}
  if call.file.declared[sequence] then
    return ""
  end
  call.file.declared[sequence] = true
  return "\\scholiaDeclareSequence{" .. sequence .. "}{form=" .. form .. "}\n"
end

-- The drawing of a sequence for the current stage of a former list or outline.
-- A declared number gives the drawing of that stage, and 0 gives the drawing
-- without a current stage. A parameter #<k> gives a test between both, because
-- 0 names no stage. A number that names none of the stages that the document
-- declares gives the drawing without a current stage, since a current stage
-- that names no stage stops the build; the note states the loss. A spec holds
-- the sequence, the prefix of its stage names, the function draw of a current
-- stage or nil, the note of 0 or nil, and the drawing that the former package
-- made for a number beyond its stages.
local function stage_drawing(call, value, spec)
  value = keys.trim(value or "")
  if value == "" or value == "0" then
    if spec.zero then
      call.note(spec.zero)
    end
    return spec.draw(nil)
  end
  if value:match("^#%d$") then
    call.note("the drawing of the sequence " .. spec.sequence .. " tests the parameter " .. value
      .. ": 0 draws no current stage, and a number that names no declared stage stops the build"
      .. (spec.zero and ("; " .. spec.zero) or ""))
    return "\\ifnum" .. value .. "=0\\relax" .. spec.draw(nil) .. "\\else" .. spec.draw(spec.prefix .. value) .. "\\fi"
  end
  local stages = call.context.stages and call.context.stages[spec.sequence]
  local number = value:match("^%d+$") and tostring(tonumber(value))
  if number and stages and not stages.open and not stages.names[number] then
    call.note("the number " .. value .. " names no stage of the sequence " .. spec.sequence
      .. ", so the sequence draws no current stage: " .. spec.beyond)
    return spec.draw(nil)
  end
  return spec.draw(spec.prefix .. value)
end

local SESSION_LIST = {
  sequence = "course",
  prefix = "",
  draw = function(current)
    return current and ("\\scholiasequence[current=" .. current .. "]{course}") or "\\scholiasequence{course}"
  end,
  zero = "the session list 0 draws every session in black, where the former list drew them in grey",
  beyond = "the classic list draws every session in black, where the former list drew them in grey",
}

-- \begin{sessionList}[<skip>]{<current>}: the declaration of the sequence course
-- at the first list of a file, before the stages that the list holds or reads,
-- and the spacing as a setup key; the end of the list draws the sequence with
-- its current stage.
handlers["session-list"] = function(call)
  call.finish = stage_drawing(call, call.values[2], SESSION_LIST)
  local setup = ""
  if not blank(call.values[1]) then
    setup = "\\scholiaclassicsetup{sequence/stage skip=" .. keys.trim(call.values[1]) .. "}"
  end
  local declaration = declare(call, "course", "list")
  if setup == "" then
    return (declaration:gsub("\n$", ""))
  end
  return declaration .. setup
end

-- \sessionItem{<n>}{<title>}: a stage of the sequence course, which the list declares.
handlers["session-stage"] = function(call)
  local n, title = call.values[1], call.values[2]
  if not n or not title then
    return nil
  end
  return "\\scholiaDeclareStage{course}{" .. keys.trim(n) .. "}{title={" .. title .. "}}"
end

-- \outlineStep{<index>}{<x>}{<y>}{<colour>}{<title>}{<subtitle>}: a stage s<index>
-- of the sequence outline, so that a path of a link still names the node s<index>.
handlers["outline-step"] = function(call)
  local v = call.values
  for n = 1, 6 do
    if v[n] == nil then
      call.note("\\outlineStep has fewer than six arguments; the call stays")
      return nil
    end
  end
  local list = {"title={" .. v[5] .. "}"}
  if not blank(v[6]) then
    list[#list + 1] = "subtitle={" .. v[6] .. "}"
  end
  if not blank(v[4]) then
    list[#list + 1] = "color=" .. keys.trim(v[4])
  end
  list[#list + 1] = "engine/tikz={at={(" .. keys.trim(v[2]) .. "," .. keys.trim(v[3]) .. ")}}"
  return declare(call, "outline", "diagram") .. "\\scholiaDeclareStage{outline}{s" .. keys.trim(v[1]) .. "}{"
    .. table.concat(list, ", ") .. "}"
end

-- \outlineArrow{<from>}{<to>}{<path>}: a link of the sequence outline.
handlers["outline-link"] = function(call)
  local v = call.values
  if not (v[1] and v[2] and v[3]) then
    return nil
  end
  local options = blank(v[3]) and "" or ("engine/tikz={path={" .. keys.trim(v[3]) .. "}}")
  return "\\scholiaDeclareLink{outline}{" .. keys.trim(v[1]) .. "}{" .. keys.trim(v[2]) .. "}{" .. options .. "}"
end

local OUTLINE = {
  sequence = "outline",
  prefix = "s",
  draw = function(current)
    return "\\scholiasequence[form=diagram" .. (current and (", current=" .. current) or "") .. "]{outline}"
  end,
  beyond = "the classic diagram draws every step in its tint, where the former outline dimmed every step",
}

-- \outlineRender{<index>}: the diagram of the sequence outline.
handlers["outline-render"] = function(call)
  return stage_drawing(call, call.values[1], OUTLINE)
end

-- \outlineFrame{<index>}: a frame with the title of the outline and its diagram.
handlers["outline-frame"] = function(call)
  local title = call.context.outline_frame_title or "Outline"
  return "\\begin{frame}{" .. title .. "}\n  \\small\\centering\n  \\vspace{0.2cm}\n  "
    .. stage_drawing(call, call.values[1], OUTLINE) .. "\n\\end{frame}"
end

local OUTLINE_KEYS = {["box width"] = "stage width", ["box height"] = "stage height",
  ["box font"] = "stage font", scale = "scale"}

-- \outlineSet{<keys>}: the sizes of the diagram as keys of \scholiaclassicsetup; the
-- frame title passes to the frames that follow.
handlers["outline-setup"] = function(call)
  local list = {}
  for _, item in ipairs(keys.items(call.values[1] or "")) do
    local key, value = keys.key(item), keys.value(item)
    if OUTLINE_KEYS[key] then
      list[#list + 1] = "sequence/" .. OUTLINE_KEYS[key] .. "=" .. (value or "")
    elseif key == "frame title" then
      call.context.outline_frame_title = value
    else
      call.note("the outline key " .. key .. " has no replacement")
    end
  end
  if #list == 0 then
    return ""
  end
  return "\\scholiaclassicsetup{" .. table.concat(list, ", ") .. "}"
end

local LAYOUTS = {objective = "banner", frametitle = "title-banner", progressbar = "progress-bar"}

-- \scholiaBeamerSetup{<keys>}: the layout of SlateFlow and its Beamer colours.
handlers["beamer-setup"] = function(call)
  local lines = {}
  for _, item in ipairs(keys.items(call.values[1] or "")) do
    local key, value = keys.key(item), keys.value(item)
    if key == "headline mode" and LAYOUTS[value or ""] then
      lines[#lines + 1] = "\\SetKeys[slateflow]{layout=" .. LAYOUTS[value] .. "}"
    elseif key == "frametitle underline color" then
      lines[#lines + 1] = "\\setbeamercolor{slateflow title rule}{fg=" .. value .. "}"
    elseif key == "progress color" then
      lines[#lines + 1] = "\\setbeamercolor{slateflow progress bar}{fg=" .. value .. "}"
    else
      call.note("the Beamer key " .. key .. " has no replacement; step 4 of the migration guide replaces it")
    end
  end
  return table.concat(lines, "\n")
end

return handlers
