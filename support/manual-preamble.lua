-- support/manual-preamble.lua
-- Ships the preamble support/manual.tex, which the four manuals share, in the
-- CTAN and TDS archives of a package. l3build copies the documentation from
-- docfiledir only, so without these lines the archives hold the sources of a
-- manual but not its preamble.
--
-- Usage, in the build.lua of a package:
--   dofile(maindir .. "/support/manual-preamble.lua")(maindir)
--
-- l3build defines install_files and copyctan before it reads build.lua, so the
-- functions below replace them and call them first.

return function(maindir)
  local preamble = "manual.tex"
  local support = maindir .. "/support"

  -- The target ctan calls install_files with full set to true, which writes
  -- the TDS tree; the target install leaves full unset and ships no manual.
  local install_files_l3build = install_files
  function install_files(target, full, dry_run)
    local errorlevel = install_files_l3build(target, full, dry_run)
    if errorlevel ~= 0 or not full or dry_run then
      return errorlevel
    end
    return cp(preamble, support, target .. "/doc/" .. moduledir)
  end

  local copyctan_l3build = copyctan
  function copyctan()
    copyctan_l3build()
    cp(preamble, support, ctandir .. "/" .. ctanpkg)
  end
end
