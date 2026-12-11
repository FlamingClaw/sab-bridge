--id:1796953470850
--to:o_oFlame3
local LP = game.Players.LocalPlayer local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local U = T.unstick
print(B.me, "night", tostring(workspace:FindFirstChild("NightSeats") ~= nil), "camp", tostring(T.campFirst), "paused:", tostring(LP:GetAttribute("AutoRollPaused")), "pad", tostring(T.padName()), "padAge", U.padSince and math.floor(os.clock() - U.padSince) or "-", "pAge", U.pausedSince and math.floor(os.clock() - U.pausedSince) or "-", "pulls", U.pulls, "at", math.floor(U.at - os.clock()), "tr", tostring(T.tr.active), "mode", tostring(T.mode), "| CHURN", tostring(SAB.S.status), tostring(SAB.S.reason))
local n = #T.log local L = {} for i = math.max(1, n - 8), n do L[#L+1] = tostring(T.log[i]):sub(1, 140) end print(table.concat(L, "\n"))
