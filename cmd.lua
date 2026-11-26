--id:1795689829214
--to:trashgame6o9,FlamedYou2
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local d = SAB.PX.data()
local n = {} for _, p in ipairs(d.pets or {}) do n[#n+1] = SAB.PX.nice(p.name, p.variant) end
local t = {} for _, tm in ipairs(d.teams or {}) do t[#t+1] = tm.name .. "(" .. #(tm.pets or {}) .. ")" end
print(B.me, "pets:", table.concat(n, ", "), "| teams:", table.concat(t, ", "), "| wearing", SAB.TM.current(), #(d.equipped or {}), "| build:", SAB.FU.buildMsg, "| got", T.pet.got)
