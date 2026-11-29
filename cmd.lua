--id:1795959737285
--to:FlamedYou2
local SAB = getgenv().SAB
local PF = SAB.PF
local st = SAB.S.plot:FindFirstChild("SquishyStack")
local before = #st:GetDescendants()
local tc = PF.topsFind and PF.topsFind()
local hooked = tc and tc.old ~= nil
local r = "none"
if tc then
  if not hooked then r = "tops(true) " .. tostring(PF.tops(true))
  else
    pcall(debug.setupvalue, tc.re, 1, -1000)
    local ok, e = pcall(tc.re)
    r = "re-applied " .. tostring(ok) .. " " .. tostring(e)
  end
end
task.wait(4)
print(B.me, "tc", tostring(tc ~= nil), "hooked", tostring(hooked), "|", r, "| stack parts", before, "->", #st:GetDescendants(), "| mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
