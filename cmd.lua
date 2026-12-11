--id:1796963152170
--to:o_oFlame3
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local QX = SAB.QX
local c = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("pulled the lever") or s:find("lever") then c[#c+1] = s:sub(1, 90) end end
local churn = 0 for _, l in ipairs(SAB.logAll or {}) do if tostring(l):lower():find("lever") then churn = churn + 1 end end
print(B.me, "AutoRollOn", tostring(LP:GetAttribute("AutoRollOn")), "paid", tostring(LP:GetAttribute("AutoRoll")), "derbyPullOn", tostring(T.derbyPullOn()), "dp.pulls", T.dp.pulls, "unstick pulls", T.unstick.pulls, "selfRoll", T.self and T.self.pulls, "| CHURN quest pulls left", tostring(QX.pullLeft), "CHURN lever log lines", churn, "| team lever lines:", table.concat(c, " / "))
