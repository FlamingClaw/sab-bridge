--id:1795689166009
--to:all
local SAB = getgenv().SAB
local PX, FU, C = SAB.PX, SAB.FU, SAB.CFG
local d = PX.data() or {}
local pets = d.pets or {}
local I = PX.info()
local byR, vars, top = {}, {}, {}
for _, p in ipairs(pets) do
  local inf = I and I.Pets[p.name]
  local r = inf and inf.rarity or "?"
  byR[r] = (byR[r] or 0) + 1
  local v = (p.variant and p.variant ~= "") and p.variant or "reg"
  vars[v] = (vars[v] or 0) + 1
end
local o = {} for r, n in pairs(byR) do o[#o+1] = r .. "=" .. n end table.sort(o)
local ov = {} for v, n in pairs(vars) do ov[#ov+1] = v .. "=" .. n end table.sort(ov)
local need = "?"
pcall(function() need = FU.needFor("") end)
print(B.me, "pets", #pets, "/", d.maxOwned, "| slots", d.slots, "| fuse copies", need, "| PetBuy", C.PetBuy, "PetWish", C.PetWish, "AutoFuse", C.AutoFuse, "Teams", C.Teams, "AutoBuild", C.AutoBuild)
print("  by rarity:", table.concat(o, " "), "| variants:", table.concat(ov, " "))
print("  buy:", PX.buyMsg, "| fuse:", FU.fuseMsg, "| build:", FU.buildMsg)
print("  teams:", C.TeamNormal, "|", C.TeamFull, "|", C.TeamGlaze, "|", C.TeamWax)
