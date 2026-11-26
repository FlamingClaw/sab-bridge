--id:1795689405831
--to:all
local d = getgenv().SAB.PX.data() or {}
local t = {}
for i, tm in ipairs(d.teams or {}) do t[#t+1] = tostring(tm.name or tm.n or i) .. "(" .. #(tm.ids or tm.pets or {}) .. ")" end
print(B.me, "saved teams:", #t, table.concat(t, ", "), "| teamsMax", d.teamsMax, "| equipped", #(d.equipped or {}), "| current", getgenv().SAB.TM.current())
