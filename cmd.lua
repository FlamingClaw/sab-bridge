--id:1794965840632
local B = ...
local SAB = getgenv().SAB
local t0 = os.clock()
while os.clock() - t0 < 150 do
  local L = table.concat(SAB.logAll, "\n")
  if L:find("wax done on station 1", 1, true) or L:find("GLAZED", 1, true) then task.wait(20) break end
  task.wait(3)
end
local t = {}
for i = math.max(1, #SAB.logAll - 25), #SAB.logAll do t[#t+1] = SAB.logAll[i] end
print(table.concat(t, "\n"))
print("teams:", SAB.TM.msg, "| switches", SAB.TM.switches, "finished", SAB.TM.finished, "glazed", SAB.TM.glazed)
print("build:", SAB.FU.buildMsg)
local d = SAB.PX.data()
print("wearing:", (function() local n = {} for _, id in ipairs(d.equipped) do for _, p in ipairs(d.pets) do if p.id == id then n[#n+1] = SAB.PX.nice(p.name, p.variant) end end end return table.concat(n, ", ") end)())
