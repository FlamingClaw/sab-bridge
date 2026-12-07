--id:1796665902093
--to:trashgame6o9
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local n = #T.log local L = {} for i = math.max(1, n - 5), n do L[#L + 1] = tostring(T.log[i]):sub(1, 80) end
print(B.me, "team", tostring(T.version), "hk", tostring(T.hkAt or (T.housekeepAt)), "arOn", tostring(LP:GetAttribute("AutoRollOn")), "unstick", tostring(T.unstick and T.unstick.pulls), "| place", game.PlaceId, "| log:", table.concat(L, " / "))
