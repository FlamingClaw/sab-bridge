--id:1795713044905
--to:all
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local d = SAB.PX.data()
local inv = T.inventory(d)
local big, huge, reg = 0, 0, 0
for _, e in pairs(inv) do reg = reg + e.all[""] big = big + e.all.Big huge = huge + e.all.Huge end
local team = {}
for _, tm in ipairs(d.teams or {}) do if tm.name == "farm" then for _, id in ipairs(tm.pets or {}) do for _, p in ipairs(d.pets) do if tostring(p.id) == tostring(id) then team[#team+1] = SAB.PX.nice(p.name, p.variant) end end end end end
print(("%s pets %d/%s (r%d B%d H%d) | farm team: %s | trades %d fused %d | %s"):format(B.me, #(d.pets or {}), tostring(d.maxOwned), reg, big, huge, table.concat(team, ", "), T.pet.trades, T.pet.fused, tostring(SAB.FU.buildMsg)))
if B.me == "o_oFlame3" then
  local o = T.owedRead() for a, t in pairs(o) do for n, c in pairs(t) do print("   owes", a, c, "Huge", n) end end
  for i = math.max(1, #T.log - 30), #T.log do if T.log[i]:find("TRADE") or T.log[i]:find("owe") or T.log[i]:find("Huge") then print("  ", T.log[i]) end end
end
