--id:1796710758407
--to:all
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local LP = game.Players.LocalPlayer
local errs = 0 for i = 1, #T.log do if tostring(T.log[i]):find("error") then errs = errs + 1 end end
local n = 0 for i = 1, #T.log do if tostring(T.log[i]):find("stuck") then n = n + 1 end end
print(B.me, "dp pulls", T.dp.pulls, "asked", T.dp.asked, "| errors", errs, "stuck", n, "| held", tostring(LP:GetAttribute("SquishyEquipped")), "drop", tostring(T.dropBest), "| AR", tostring(LP:GetAttribute("AutoRollOn")), "| mode", tostring(T.mode):sub(1, 70))
