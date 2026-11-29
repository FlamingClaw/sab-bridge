--id:1795959589085
--to:FlamedYou2
local SAB = getgenv().SAB
local C = SAB.CFG
local before = #workspace:GetDescendants()
local ok, err = pcall(SAB.PF.applyAll)
task.wait(3)
collectgarbage()
local after = #workspace:GetDescendants()
print(B.me, "HideBases", tostring(C.HideBases), "HideMine", tostring(C.HideMine), "Lite", tostring(C.Lite), "NoRender", tostring(C.NoRender), "| applyAll", tostring(ok), tostring(err),
  "| parts", before, "->", after, "| mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
