--id:1795712819142
--to:all
local U = getgenv().SAB.U
local n = 0
for _, c in ipairs(U.alt:GetChildren()) do
  if c:IsA("Frame") and not (U.altNote and U.altNote:IsDescendantOf(c)) then c:Destroy() n = n + 1 end
end
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/c9d24db49cba486f4578dced0ff8b528040c79bc/team.lua"))() end)
task.wait(10)
local T = getgenv().SAB_TEAM
local cards = 0 for _, c in ipairs(U.alt:GetChildren()) do if c:GetAttribute("SABTeam") then cards = cards + 1 end end
print(B.me, "team v" .. T.version, "| old cards removed", n, "| cards now", cards, "| pop-ups dismissed", T.pops.n)
