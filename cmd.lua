--id:1796962253414
--to:o_oFlame3
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
T.mode = "PROBE"
local pads, rolls = {}, SAB.S.rolls
for i = 1, 8 do pads[#pads+1] = tostring(T.padName()) .. (LP:GetAttribute("AutoRollPaused") and "(P)" or "") task.wait(3) end
local RS = game:GetService("ReplicatedStorage")
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
print(B.me, "mode now", tostring(T.mode):sub(1, 80), "| pads", table.concat(pads, ","), "| CHURN rolls", rolls, "->", SAB.S.rolls, "running", tostring(SAB.S.running), "reason", tostring(SAB.S.reason):sub(1, 80), "| derby", tostring(ok and (st.data or st).gw.derby.mine), "| tr", tostring(T.tr.active), tostring(T.tr.role), "fz", T.fz.miss, "AR rules", tostring(LP:GetAttribute("AutoRollRules")):sub(1, 80))
