-- scholia/scripts/rewrite/keys.lua
-- The key lists of the rewrite script: their items, the key and the value of an
-- item, and the name and the colour of a former icon file, which the rules and
-- the named transformations both read.

local keys = {}

function keys.trim(text)
  return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- The items of a key list, split at the commas outside braces.
function keys.items(text)
  local items, depth, start = {}, 0, 1
  for i = 1, #text do
    local c = text:sub(i, i)
    if c == "{" then
      depth = depth + 1
    elseif c == "}" then
      depth = depth - 1
    elseif c == "," and depth == 0 then
      items[#items + 1] = keys.trim(text:sub(start, i - 1))
      start = i + 1
    end
  end
  items[#items + 1] = keys.trim(text:sub(start))
  local result = {}
  for _, item in ipairs(items) do
    if item ~= "" then
      result[#result + 1] = item
    end
  end
  return result
end

function keys.key(item)
  return keys.trim(item:match("^([^=]*)") or item)
end

-- The value of an item, without the braces that protect it; nil for an item without =.
function keys.value(item)
  local value = item:match("^[^=]*=(.*)$")
  if not value then
    return nil
  end
  value = keys.trim(value)
  return value:match("^{(.*)}$") or value
end

-- The name of a former icon file, the colour that the file drew, and the two
-- colours of a file that drew two; nil when the file has no name.
function keys.icon(data, file)
  local stem = keys.trim(file):gsub("%.pdf$", "")
  local name = data.icons.renamed[stem] or (data.icons.registered[stem] and stem)
  if not name then
    return nil
  end
  return name, data.icons.colors[stem], data.icons.two_tone[stem]
end

-- A key list in brackets, or the empty string for no key.
function keys.bracket(list)
  if #list == 0 then
    return ""
  end
  return "[" .. table.concat(list, ", ") .. "]"
end

return keys
