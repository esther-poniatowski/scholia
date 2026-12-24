-- support/tags.lua
-- The version tags of a package and the tests of its minimum dates. l3build
-- tag calls the function update_tag of the build file for each file of
-- tagfiles, and tags.update_tag(version, requirements) returns that function.
-- It writes the version of the package and the tag date into the
-- identification line of each module, and the minimum date of each required
-- package, from the table requirements of the build file, into each date test.
--
-- A date test follows the \RequirePackage of a module of another package, in
-- expl3 syntax, and names that minimum date twice:
--
--   \IfPackageAtLeastTF { <module> } { <date> } { }
--     { \PackageError { <requiring module> }
--         { <package>~requires~<required package>~of~<date>~or~later } { } }
--
-- The check step checks.requirement_dates reads the tests with tags.date_tests.

local tags = {}

local DATE = "%d%d%d%d%-%d%d%-%d%d"
local NAME = "[%w%-]+"
local DATE_TEST = "\\IfPackageAtLeastTF%s*{%s*(" .. NAME .. ")%s*}%s*{%s*(" .. DATE .. ")%s*}%s*{%s*}%s*"
  .. "{%s*\\PackageError%s*{%s*(" .. NAME .. ")%s*}%s*{%s*(" .. NAME .. ")~requires~(" .. NAME .. ")~of~("
  .. DATE .. ")~or~later%s*}%s*{%s*}%s*}"

-- The date tests of a file, in their order, each with its first and last
-- character, the tested module, its date, the requiring module, the requiring
-- package, the required package and the date of the message.
function tags.date_tests(content)
  local tests = {}
  local position = 1
  while true do
    local first, last, tested, date, requiring, package, required, message_date =
      string.find(content, DATE_TEST, position)
    if not first then
      return tests
    end
    tests[#tests + 1] = {first = first, last = last, module = tested, date = date, requiring = requiring,
      package = package, required = required, message_date = message_date}
    position = last + 1
  end
end

function tags.update_tag(version, requirements)
  return function(file, content, tagname, tagdate)
    if tagname and tagname ~= version then
      error("The tag name " .. tagname .. " differs from the version " .. version
        .. " in the build file of " .. module .. "; change packageversion instead.")
    end
    content = string.gsub(content, "(\\ProvidesExpl%a+%s*%b{}%s*)%b{}(%s*)%b{}",
      "%1{" .. tagdate .. "}%2{" .. version .. "}")
    local slashed = (string.gsub(tagdate, "%-", "/"))
    content = string.gsub(content, "(\\Provides%a+%s*%b{}%s*%[)%d%d%d%d/%d%d/%d%d v[%w%.%-]+",
      "%1" .. slashed .. " v" .. version)
    -- From the last test to the first, so that each position still holds.
    local tests = tags.date_tests(content)
    for index = #tests, 1, -1 do
      local test = tests[index]
      local minimum = requirements[test.required]
      if not minimum then
        error(file .. " tests a date of " .. test.required .. ", which the table requirements of "
          .. module .. " does not name.")
      end
      local text = string.gsub(string.sub(content, test.first, test.last), DATE, minimum)
      content = string.sub(content, 1, test.first - 1) .. text .. string.sub(content, test.last + 1)
    end
    return content
  end
end

return tags
