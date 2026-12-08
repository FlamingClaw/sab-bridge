--id:1796712114315
--to:FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine end
local m0, p0, h0 = mine(), T.dp.pulls, SAB.HX.n
task.wait(50)
local n = #T.log local L = {} for i = math.max(1, n - 3), n do L[#L + 1] = tostring(T.log[i]):sub(1, 90) end
print(B.me, "team", T.version, "on", tostring(T.derbyPullOn()), "AR", tostring(LP:GetAttribute("AutoRollOn")), "| 60s: derby +", (mine() or 0) - (m0 or 0), "pulls +", T.dp.pulls - p0, "helps +", SAB.HX.n - h0, "| reason", tostring(SAB.S.reason):sub(1, 60), "| ", table.concat(L, " / "))
