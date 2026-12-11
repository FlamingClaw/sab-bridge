--id:1796954051753
--to:autofarmcash0,SeatOnMyPickle,Trashgame6o9o
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local n = #T.log local L = {} for i = math.max(1, n - 6), n do L[#L+1] = tostring(T.log[i]):sub(1, 130) end
print(B.me, "held", tostring(LP:GetAttribute("SquishyEquipped")), "mode", tostring(T.mode):sub(1, 160), "| churn", tostring(SAB.S.reason):sub(1, 90), "| dp pulls", T.dp.pulls, "nextAt", math.floor(T.dp.nextAt - os.clock()), "\n" .. table.concat(L, "\n"))
