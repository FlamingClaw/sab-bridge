--id:1796953901670
--to:o_oFlame3,PINKYSAYSG
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local n = #T.log local L = {} for i = math.max(1, n - 14), n do L[#L+1] = tostring(T.log[i]):sub(1, 130) end
print(B.me, "mode", tostring(T.mode):sub(1,120), "paused", tostring(LP:GetAttribute("AutoRollPaused")), "pad", tostring(T.padName()), "\n" .. table.concat(L, "\n"))
