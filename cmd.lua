--id:1797388211598
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local LP = game.Players.LocalPlayer
local errs = 0 for _, l in ipairs(T.log) do if l:lower():find("error") then errs = errs + 1 end end
print(B.me, "v" .. T.version, "err", errs, "srv", T.serverKind(), "run", tostring(SAB.S.running), "inc", string.format("%.2e", LP:GetAttribute("IncomePerSecond") or 0),
  "mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()), "held", tostring(LP:GetAttribute("SquishyEquipped")), "|", tostring(T.mode):sub(1, 80))
