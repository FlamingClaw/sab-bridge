--id:1797114455807
--to:o_oFlame3
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local t = {} for k, v in pairs(SAB.CFG.Targets) do if v then t[#t+1] = k end end table.sort(t)
local n = {} for k in pairs(SAB.IX.need or {}) do n[#n+1] = k end table.sort(n)
local w = {} for k in pairs(SAB.CFG.WaxOk or {}) do w[#w+1] = k end
print(B.me, "Targets:", table.concat(t, ","), "| own index needs:", table.concat(n, ","), "| WaxOk:", table.concat(w, ","), "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| rules", tostring(LP:GetAttribute("AutoRollRules")):sub(1, 200), "| mode", tostring(T.mode):sub(1, 120))
