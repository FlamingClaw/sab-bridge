--id:1796944394644
--to:GrayHairedFairy,SeatOnMyPickle,YourSeniorPapi,autofarmcash0
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local n = #T.log local L = {} for i = math.max(1, n - 3), n do L[#L+1] = tostring(T.log[i]):sub(10, 100) end
local F = T.fill or {}
local ok, v = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
print(B.me, "mode", tostring(T.mode):sub(1, 110), "| reason", tostring(SAB.S.reason):sub(1, 70), "| fill", tostring(F.best), "/", tostring(F.cap), "stack", #(st.entries or {}), "/", tostring(st.capacity), "| up", tostring(T.up.msg):sub(1, 60), "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| ", table.concat(L, " / "))
