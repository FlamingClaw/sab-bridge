--id:1796502629655
--to:FlamedYou2
local T = getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local L = {} for i = 1, #T.log do if tostring(T.log[i]):find("Auto Roll") then L[#L + 1] = T.log[i] end end
local ok, r = pcall(T.freeAutoRoll)
task.wait(3)
print(B.me, "log:", table.concat(L, " / "), "| call", tostring(ok), tostring(r), "| top", tostring(T.RANKS[#T.RANKS]), "| on", tostring(LP:GetAttribute("AutoRollOn")), "stop", tostring(LP:GetAttribute("AutoRollStop")), "rules", tostring(LP:GetAttribute("AutoRollRules")):sub(1, 80))
