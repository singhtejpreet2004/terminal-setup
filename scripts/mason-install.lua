-- Install the Mason packages named in $TS_TOOLS and wait until every install has ended.
-- LazyVim may already be installing some of them in the background, so those are only waited for.
local registry = require("mason-registry")
registry.refresh()
local pkgs = {}
for name in vim.env.TS_TOOLS:gmatch("%S+") do
  local ok, pkg = pcall(registry.get_package, name)
  if ok then
    pkgs[#pkgs + 1] = pkg
    if not pkg:is_installed() and not pkg:is_installing() then pcall(pkg.install, pkg) end
  else
    print("unknown package: " .. name)
  end
end
vim.wait(540000, function()
  for _, pkg in ipairs(pkgs) do
    if pkg:is_installing() then return false end
  end
  return true
end, 300)
