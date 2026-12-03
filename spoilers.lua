-- This is the main script that generates the spoilers data.

local lua = arg[1]

-- List of versions and DLCs
require 'versions'

-- Generate releases in order, and master last so it can fall back to the latest
-- release descriptions.
local ordered_versions = {}
for version in pairs(versions) do
  ordered_versions[#ordered_versions + 1] = version
end
table.sort(ordered_versions, function(a, b)
  if a == 'master' then return false end
  if b == 'master' then return true end
  return a < b
end)

for _,version in ipairs(ordered_versions) do
  os.execute(lua..' class_spoilers.lua '..version)
  os.execute(lua..' race_spoilers.lua '..version)
  os.execute(lua..' talent_spoilers.lua '..version)
  os.execute(lua..' browse_spoilers.lua '..version)
end

