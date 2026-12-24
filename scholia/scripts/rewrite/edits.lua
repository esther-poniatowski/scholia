-- scholia/scripts/rewrite/edits.lua
-- The edits of the rewrite script. An edit replaces the bytes first to last of
-- a text with its text; an insertion has last = first - 1. The edits of one text
-- apply from the last position to the first, so that each position, computed on
-- the original text, stays valid. The module also writes a unified diff that
-- git apply accepts.

local edits = {}

-- Applies a list of edits to a text, and fails on two edits that overlap.
function edits.apply(text, list)
  local sorted = {}
  for _, edit in ipairs(list) do
    sorted[#sorted + 1] = edit
  end
  table.sort(sorted, function(a, b)
    if a.first ~= b.first then
      return a.first < b.first
    end
    return a.last < b.last
  end)
  for k = 2, #sorted do
    local previous, current = sorted[k - 1], sorted[k]
    if current.first <= previous.last then
      error(string.format("the edits of bytes %d-%d and %d-%d overlap",
        previous.first, previous.last, current.first, current.last))
    end
  end
  local result = text
  for k = #sorted, 1, -1 do
    local edit = sorted[k]
    result = result:sub(1, edit.first - 1) .. edit.text .. result:sub(edit.last + 1)
  end
  return result
end

local function lines_of(text)
  local lines = {}
  if text == "" then
    return lines, false
  end
  for line in (text .. (text:sub(-1) == "\n" and "" or "\n")):gmatch("(.-)\n") do
    lines[#lines + 1] = line
  end
  return lines, text ~= "" and text:sub(-1) ~= "\n"
end

-- The shortest edit script between two lists of lines, by the algorithm of
-- Myers (1986), as a list of operations: "=" keeps a line, "-" deletes a line
-- of a, "+" inserts a line of b.
local function line_diff(a, b)
  local n, m = #a, #b
  local max = n + m
  local v = {[1] = 0}
  local trace = {}
  for d = 0, max do
    local snapshot = {}
    for key, value in pairs(v) do
      snapshot[key] = value
    end
    trace[d] = snapshot
    for k = -d, d, 2 do
      local x
      if k == -d or (k ~= d and (v[k - 1] or -1) < (v[k + 1] or -1)) then
        x = v[k + 1] or 0
      else
        x = (v[k - 1] or 0) + 1
      end
      local y = x - k
      while x < n and y < m and a[x + 1] == b[y + 1] do
        x, y = x + 1, y + 1
      end
      v[k] = x
      if x >= n and y >= m then
        local ops = {}
        local cx, cy = n, m
        for back = d, 1, -1 do
          local previous = trace[back]
          local ck = cx - cy
          local pk
          if ck == -back or (ck ~= back and (previous[ck - 1] or -1) < (previous[ck + 1] or -1)) then
            pk = ck + 1
          else
            pk = ck - 1
          end
          local px = previous[pk] or 0
          local py = px - pk
          while cx > px and cy > py do
            ops[#ops + 1] = "="
            cx, cy = cx - 1, cy - 1
          end
          if cx == px then
            ops[#ops + 1] = "+"
          else
            ops[#ops + 1] = "-"
          end
          cx, cy = px, py
        end
        while cx > 0 and cy > 0 do
          ops[#ops + 1] = "="
          cx, cy = cx - 1, cy - 1
        end
        local ordered = {}
        for k2 = #ops, 1, -1 do
          ordered[#ordered + 1] = ops[k2]
        end
        return ordered
      end
    end
  end
  return {}
end

-- A unified diff of a file between its old and new texts, with three lines of
-- context, or the empty string when the texts are equal.
function edits.diff(path, old, new)
  if old == new then
    return ""
  end
  local a, a_open = lines_of(old)
  local b, b_open = lines_of(new)
  -- A last line without a final break differs from the same line with one, so
  -- the comparison keys mark it.
  local function keys(lines, open)
    local result = {}
    for k, line in ipairs(lines) do
      result[k] = line
    end
    if open and #result > 0 then
      result[#result] = result[#result] .. "\n(no final break)"
    end
    return result
  end
  local ops = line_diff(keys(a, a_open), keys(b, b_open))
  -- Each entry: the operation, the line, its number in a and in b.
  local entries = {}
  local i, j = 0, 0
  for _, op in ipairs(ops) do
    if op == "=" then
      i, j = i + 1, j + 1
      entries[#entries + 1] = {op = " ", line = a[i], ai = i, bj = j}
    elseif op == "-" then
      i = i + 1
      entries[#entries + 1] = {op = "-", line = a[i], ai = i, bj = j}
    else
      j = j + 1
      entries[#entries + 1] = {op = "+", line = b[j], ai = i, bj = j}
    end
  end
  local out = {"--- a/" .. path, "+++ b/" .. path}
  local context = 3
  local k = 1
  while k <= #entries do
    if entries[k].op ~= " " then
      local start = math.max(1, k - context)
      while start > 1 and entries[start - 1].op ~= " " do
        start = start - 1
      end
      local stop = k
      local quiet = 0
      local s = k
      while s <= #entries do
        if entries[s].op == " " then
          quiet = quiet + 1
          if quiet > 2 * context then
            break
          end
        else
          quiet = 0
          stop = s
        end
        s = s + 1
      end
      local finish = math.min(#entries, stop + context)
      local a_start, b_start, a_count, b_count = nil, nil, 0, 0
      local body = {}
      for e = start, finish do
        local entry = entries[e]
        if entry.op ~= "+" then
          a_count = a_count + 1
          a_start = a_start or entry.ai
        end
        if entry.op ~= "-" then
          b_count = b_count + 1
          b_start = b_start or entry.bj
        end
        body[#body + 1] = entry.op .. entry.line
        if (entry.op ~= "+" and entry.ai == #a and a_open) or (entry.op == "+" and entry.bj == #b and b_open) then
          body[#body + 1] = "\\ No newline at end of file"
        end
      end
      a_start = a_start or (entries[start].ai)
      b_start = b_start or (entries[start].bj)
      if a_count == 0 then
        a_start = entries[start].ai
      end
      if b_count == 0 then
        b_start = entries[start].bj
      end
      out[#out + 1] = string.format("@@ -%d,%d +%d,%d @@", a_start, a_count, b_start, b_count)
      for _, line in ipairs(body) do
        out[#out + 1] = line
      end
      k = finish + 1
    else
      k = k + 1
    end
  end
  return table.concat(out, "\n") .. "\n"
end

return edits
