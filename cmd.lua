--id:1795292643929
local SAB = getgenv().SAB
local d = SAB.PX.data()
local byId = {} for _, p in ipairs(d.pets) do byId[tostring(p.id)] = p end
for _, t in ipairs(d.teams) do local n = {} for _, id in ipairs(t.pets) do local p = byId[tostring(id)] n[#n + 1] = p and ((p.variant ~= "" and p.variant .. " " or "") .. p.name) or "?" end print(t.name, table.concat(n, ", ")) end
local o = 0 for _, p in ipairs(d.pets) do if p.name == "Ostrich" then o = o + 1 end end print("ostriches", o, "| pets", #d.pets)
print("build:", SAB.FU.buildMsg, "| fuse:", SAB.FU.fuseMsg)
local ok, r = pcall(SAB.FU.rebuild) print("rebuild now", ok, r, SAB.FU.buildMsg)
