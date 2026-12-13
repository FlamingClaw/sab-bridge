--id:1797125113645
--to:o_oFlame3
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local L = {} for i = math.max(1, #T.log - 6), #T.log do L[#L+1] = tostring(T.log[i]):sub(1, 110) end
print(B.me, "AR", tostring(LP:GetAttribute("AutoRollOn")), "paused", tostring(LP:GetAttribute("AutoRollPaused")), "pad", tostring(T.padName()), "held", tostring(LP:GetAttribute("SquishyEquipped")), "running", tostring(SAB.S.running), "reason", tostring(SAB.S.reason):sub(1, 80), "mode", tostring(T.mode):sub(1, 80), "tr", tostring(T.tr.active), "step", tostring(T.stepName), math.floor(os.clock() - T.tickAt), "\n" .. table.concat(L, "\n"))
