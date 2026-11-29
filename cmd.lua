--id:1795959604946
--to:FlamedYou2
local SAB = getgenv().SAB
local C = SAB.CFG
local before = #workspace:GetDescendants()
local ok, err = pcall(SAB.PF.applyAll)
task.wait(3)
pcall(collectgarbage, "collect")
local after = #workspace:GetDescendants()
print(B.me, "HideBases", tostring(C.HideBases), "HideMine", tostring(C.HideMine), "Lite", tostring(C.Lite), "NoRender", tostring(C.NoRender), "| applyAll", tostring(ok), tostring(err),
  "| parts", before, "->", after, "| mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
