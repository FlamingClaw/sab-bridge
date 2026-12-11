--id:1796980360646
--to:o_oFlame3
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
if not SAB.S.running and not T.tr.active then SAB.S.running = true print("set running") end
local L = {} for i = math.max(1, #T.log - 8), #T.log do L[#L+1] = tostring(T.log[i]):sub(1, 120) end
print(B.me, "running", tostring(SAB.S.running), "tr", tostring(T.tr.active), tostring(T.tr.stage), "AR paused", tostring(LP:GetAttribute("AutoRollPaused")), "reason", tostring(SAB.S.reason):sub(1, 90), "\n" .. table.concat(L, "\n"))
