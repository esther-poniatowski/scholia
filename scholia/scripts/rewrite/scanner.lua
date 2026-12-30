-- scholia/scripts/rewrite/scanner.lua
-- The scanner of the rewrite script. It cuts a source text into tokens that
-- keep their byte positions, so that an edit replaces exact bytes and leaves the
-- rest of the text unchanged, and it reads the arguments of a command in the
-- way that ltcmd reads them.
--
-- A token holds the fields kind, first and last (the positions of its first and
-- last bytes) and text. The kinds are:
--   cs        a control word or a control symbol; name holds its name
--   comment   from % to the end of its line, without the line break
--   verbatim  a verbatim region: an environment of the verbatim set from its
--             \begin to the end of its \end, or \verb and \lstinline with
--             their argument
--   open      {, whose depth is the depth inside the group
--   close     }, whose depth is the depth inside the group that it closes
--   space     a run of spaces and tabs
--   newline   one line break
--   param     # with its digit
--   char      [, ], * or a run of other characters

local scanner = {}

-- The environments whose body the script never reads; an option of the script
-- adds others.
scanner.VERBATIM = {"verbatim", "verbatim*", "Verbatim", "Verbatim*", "BVerbatim", "LVerbatim",
  "lstlisting", "minted", "comment"}

local SPECIAL = "[\\%%{}#%[%]%*%s]"

function scanner.tokenize(text, options)
  options = options or {}
  local verbatim = {}
  for _, name in ipairs(scanner.VERBATIM) do
    verbatim[name] = true
  end
  for _, name in ipairs(options.verbatim or {}) do
    verbatim[name] = true
  end
  local tokens, notes = {}, {}
  local n = #text
  local i, depth, letter_at = 1, 0, false
  local function push(token)
    token.text = text:sub(token.first, token.last)
    tokens[#tokens + 1] = token
  end
  -- A note asks for an action, unless informative is true: \makeatletter and a
  -- catcode stay in a correct document, so their notes recur at each run.
  local function note(position, message, informative)
    notes[#notes + 1] = {position = position, message = message, action = not informative}
  end
  -- The end of an inline verbatim argument that starts at position j: a group
  -- or the text up to the next occurrence of its delimiter on the same line.
  local function inline_end(j)
    local delimiter = text:sub(j, j)
    if delimiter == "{" then
      local level = 0
      for k = j, n do
        local c = text:sub(k, k)
        if c == "{" then
          level = level + 1
        elseif c == "}" then
          level = level - 1
          if level == 0 then
            return k
          end
        elseif c == "\n" then
          return nil
        end
      end
      return nil
    end
    if delimiter == "" or delimiter:match("[%s%a]") then
      return nil
    end
    local k = text:find(delimiter, j + 1, true)
    local line = text:find("\n", j + 1, true)
    if not k or (line and line < k) then
      return nil
    end
    return k
  end
  while i <= n do
    local c = text:sub(i, i)
    if c == "\\" then
      local word = text:match(letter_at and "^[%a@]+" or "^%a+", i + 1)
      local name, last
      if word then
        name, last = word, i + #word
      elseif i < n then
        local symbol = text:match("^[%z\1-\127-27\194-\244][\128-\191]*", i + 1)
        name, last = symbol, i + #symbol
      else
        name, last = "", i
      end
      local region_end
      if name == "begin" then
        local env, close = text:match("^%s*{([^}]*)}()", last + 1)
        if env and verbatim[env] then
          local finish = "\\end{" .. env .. "}"
          local at = text:find(finish, close, true)
          if at then
            region_end = at + #finish - 1
          else
            note(i, "the verbatim environment " .. env .. " has no end")
            region_end = n
          end
        end
      elseif name == "verb" or name == "lstinline" then
        local j = last + 1
        if name == "verb" and text:sub(j, j) == "*" then
          j = j + 1
        end
        if name == "lstinline" and text:sub(j, j) == "[" then
          local close = text:find("]", j, true)
          j = close and close + 1 or j
        end
        -- \lstinline before the end of a group, as in the definition
        -- \newcommand{\code}{\lstinline[style=inlinecode]}, reads its argument
        -- at each call of the defined command, not in this text.
        local following = text:sub(j, j)
        if not (name == "lstinline" and (following == "}" or following == "")) then
          region_end = inline_end(j)
          if not region_end then
            note(i, "the argument of \\" .. name .. " has no end on its line")
          end
        end
      end
      if region_end then
        push({kind = "verbatim", first = i, last = region_end})
        i = region_end + 1
      else
        push({kind = "cs", first = i, last = last, name = name})
        i = last + 1
        if name == "makeatletter" then
          letter_at = true
          note(last, "the scan reads @ as a letter after \\makeatletter", true)
        elseif name == "makeatother" then
          letter_at = false
        elseif name == "catcode" then
          note(last, "a change of catcode may change the meaning of the text that follows", true)
        end
      end
    elseif c == "%" then
      local line = text:find("\n", i, true)
      local last = line and line - 1 or n
      push({kind = "comment", first = i, last = last})
      i = last + 1
    elseif c == "{" then
      depth = depth + 1
      push({kind = "open", first = i, last = i, depth = depth})
      i = i + 1
    elseif c == "}" then
      push({kind = "close", first = i, last = i, depth = depth})
      depth = depth - 1
      if depth < 0 then
        note(i, "a closing brace has no opening brace")
        depth = 0
      end
      i = i + 1
    elseif c == "\n" or (c == "\r" and text:sub(i + 1, i + 1) == "\n") then
      local last = c == "\r" and i + 1 or i
      push({kind = "newline", first = i, last = last})
      i = last + 1
    elseif c == " " or c == "\t" then
      local last = text:find("[^ \t]", i) or n + 1
      push({kind = "space", first = i, last = last - 1})
      i = last
    elseif c == "#" then
      local last = text:sub(i + 1, i + 1):match("%d") and i + 1 or i
      push({kind = "param", first = i, last = last})
      i = last + 1
    elseif c == "[" or c == "]" or c == "*" then
      push({kind = "char", first = i, last = i})
      i = i + 1
    else
      local stop = text:find(SPECIAL, i) or n + 1
      push({kind = "char", first = i, last = stop - 1})
      i = stop
    end
  end
  if depth > 0 then
    note(n, depth .. " group(s) remain open at the end of the text")
  end
  return tokens, notes
end

-- The index of the token that closes the group opened at tokens[k].
local function matching_close(tokens, k)
  local depth = tokens[k].depth
  for j = k + 1, #tokens do
    if tokens[j].kind == "close" and tokens[j].depth == depth then
      return j
    end
  end
  return nil
end

-- Skips the spaces, one line break and the comments before an argument; a blank
-- line, which TeX reads as \par, stops the search.
local function skip_blanks(tokens, k)
  local newlines = 0
  while tokens[k] do
    local kind = tokens[k].kind
    if kind == "space" or kind == "comment" then
      k = k + 1
    elseif kind == "newline" then
      local commented = tokens[k - 1] and tokens[k - 1].kind == "comment"
      if not commented then
        newlines = newlines + 1
        if newlines > 1 then
          return nil
        end
      end
      k = k + 1
    else
      return k
    end
  end
  return nil
end

-- Reads the arguments of the command tokens[index] by an ltcmd specification,
-- one letter per argument: s for a star, o for an optional argument in brackets,
-- m for a mandatory argument. Each argument holds present, first and last, the
-- positions of its delimiters or of its single token, inner_first and
-- inner_last, the positions of its content; scanner.value gives that content.
-- The second result is the index of the first token after the last argument
-- that is present.
function scanner.arguments(tokens, index, spec)
  local args = {}
  local k = index + 1
  local after = k
  for letter in spec:gmatch("%a") do
    local at = skip_blanks(tokens, k)
    local token = at and tokens[at]
    local arg = {kind = letter, present = false}
    if letter == "s" then
      if token and token.kind == "char" and token.text == "*" then
        arg.present, arg.first, arg.last = true, token.first, token.last
        k = at + 1
      end
    elseif letter == "o" then
      if token and token.kind == "char" and token.text == "[" then
        local level = 0
        for j = at + 1, #tokens do
          local t = tokens[j]
          if t.kind == "open" then
            level = level + 1
          elseif t.kind == "close" then
            level = level - 1
            -- The group of the command closes first, so the bracket opens no
            -- argument: TeX reads an optional argument only with balanced braces.
            if level < 0 then
              break
            end
          elseif t.kind == "char" and t.text == "]" and level == 0 then
            arg.present, arg.first, arg.last = true, token.first, t.last
            arg.inner_first, arg.inner_last = token.last + 1, t.first - 1
            k = j + 1
            break
          end
        end
      end
    elseif letter == "m" then
      if token and token.kind == "open" then
        local j = matching_close(tokens, at)
        if j then
          arg.present, arg.first, arg.last = true, token.first, tokens[j].last
          arg.inner_first, arg.inner_last = token.last + 1, tokens[j].first - 1
          k = j + 1
        end
      elseif token and (token.kind == "cs" or token.kind == "char" or token.kind == "param") then
        local last = token.last
        if token.kind == "char" then
          local char = token.text:match("^[%z\1-\127-27\194-\244][\128-\191]*")
          last = token.first + #char - 1
        end
        arg.present, arg.first, arg.last = true, token.first, last
        arg.inner_first, arg.inner_last = token.first, last
        k = at + 1
      end
    else
      error("unknown argument type " .. letter)
    end
    if arg.present then
      after = k
    end
    args[#args + 1] = arg
  end
  return args, after
end

-- The content of an argument that is present, as source text.
function scanner.value(text, arg)
  if not arg.present then
    return nil
  end
  return text:sub(arg.inner_first or arg.first, arg.inner_last or arg.last)
end

return scanner
