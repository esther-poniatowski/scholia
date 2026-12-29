-- support/manifest.lua
-- The groups of the manifest of a package: one group per folder of the
-- package, which lists the files that the repository tracks in that folder.
-- The manifest of l3build lists the files of one folder per group, and git
-- names the tracked files, so the auxiliary files that the fixtures leave in
-- tests/ stay out. A build file returns these groups from manifest_setup.

return function()
  local handle = assert(io.popen("git ls-files -- ."))
  local folders, order = {}, {}
  for path in handle:lines() do
    local folder, name = string.match(path, "^(.*)/([^/]*)$")
    folder, name = folder or ".", name or path
    if not folders[folder] then
      folders[folder] = {}
      order[#order + 1] = folder
    end
    table.insert(folders[folder], name)
  end
  assert(handle:close(), "git ls-files failed in the package folder")
  table.sort(order)
  local groups = {
    {
      subheading = "Repository manifest",
      description = "The following groups list the files that the repository holds in the folder of the\n"
        .. "package, by folder. The archive of the package holds the files of src/, without their\n"
        .. "folders, the manual with its sources, and the text files, such as the README and the\n"
        .. "license.\n",
    },
  }
  for _, folder in ipairs(order) do
    table.sort(folders[folder])
    groups[#groups + 1] = {
      name = folder == "." and "Package folder" or ("`" .. folder .. "/`"),
      description = "",
      dir = folder,
      files = folders[folder],
      exclude = {},
      skipfiledescription = true,
      flag = false,
    }
  end
  return groups
end
