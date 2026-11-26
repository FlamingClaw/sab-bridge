--id:1795721339432
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local FU, PX = SAB.FU, SAB.PX
local I = PX.info()
local d = PX.data()
local rar = {}
for n, p in pairs(I.Pets or {}) do rar[n] = p.rarity or p.Rarity or "?" end
if B.me == "o_oFlame3" then
  local byR = {}
  for n, r in pairs(rar) do byR[r] = byR[r] or {} table.insert(byR[r], n) end
  local ks = {} for r in pairs(byR) do ks[#ks+1] = r end table.sort(ks)
  for _, r in ipairs(ks) do table.sort(byR[r]) print("RARITY", r, table.concat(byR[r], ",")) end
  local ik = {} for k in pairs(I) do ik[#ik+1] = k end table.sort(ik) print("PetInfo keys", table.concat(ik, ","))
end
local inv = T.inventory(d)
local plan = FU.dream() or {}
local lines = {}
local names = {} for n in pairs(inv) do names[n] = true end for n in pairs(plan) do names[n] = true end
local list = {} for n in pairs(names) do list[#list+1] = n end table.sort(list)
for _, n in ipairs(list) do
  local e = inv[n]
  local g = plan[n]
  local a = e and e.all or { [""] = 0, Big = 0, Huge = 0 }
  local sp = e and e.spare or { [""] = {}, Big = {}, Huge = {} }
  lines[#lines+1] = ("%s(%s) have %d/%d/%d spare %d/%d/%d plan %s"):format(n, tostring(rar[n]), a[""], a.Big, a.Huge, #sp[""], #sp.Big, #sp.Huge,
    g and (g[""] .. "/" .. g.Big .. "/" .. g.Huge) or "-")
end
print(B.me, "pets", #(d.pets or {}), "/", d.maxOwned, "slots", FU.slots(), "need", FU.needFor(""), FU.needFor("Big"))
print(table.concat(lines, "\n"))
local tms = {}
for _, tm in ipairs(d.teams or {}) do
  local nm = {}
  for _, id in ipairs(tm.pets or {}) do for _, p in ipairs(d.pets) do if tostring(p.id) == tostring(id) then nm[#nm+1] = PX.nice(p.name, p.variant) end end end
  tms[#tms+1] = tostring(tm.name) .. ": " .. table.concat(nm, ", ")
end
print("TEAMS", table.concat(tms, " | "))
print("ticks", (function() local t = {} for n, w in pairs(SAB.CFG.Pets) do if w.b or w.w then t[#t+1] = n end end table.sort(t) return table.concat(t, ",") end)())
