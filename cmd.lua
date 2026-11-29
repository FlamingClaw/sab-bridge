--id:1795986135545
--to:all
local T = getgenv().SAB_TEAM
local SAB = getgenv().SAB
local d = SAB.PX.data()
local team = {}
for _, tm in ipairs(d.teams or {}) do for _, id in ipairs(tm.pets or {}) do team[tostring(id)] = true end end
for _, id in ipairs(d.equipped or {}) do team[tostring(id)] = true end
local c, ct = {}, {}
for _, p in ipairs(d.pets or {}) do
  if p.variant == "Huge" and T.isHigh(p.name) then
    c[p.name] = (c[p.name] or 0) + 1
    if team[tostring(p.id)] then ct[p.name] = (ct[p.name] or 0) + 1 end
  end
end
local l = {} for n, k in pairs(c) do l[#l + 1] = n .. "=" .. k .. "(team " .. (ct[n] or 0) .. ")" end table.sort(l)
print(B.me, "pets", #(d.pets or {}), "/", d.maxOwned, "| trade active", tostring(T.tr.active), "| Exotic/Cosmic Huges:", table.concat(l, ", "))
