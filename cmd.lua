--id:1796502301209
--to:all
local T = getgenv().SAB_TEAM
local L = {} for i = 1, #T.log do if tostring(T.log[i]):find("ADVENT") then L[#L + 1] = tostring(T.log[i]):sub(10, 90) end end
local st = game.ReplicatedStorage.Remotes.AdventAction:InvokeServer("state")
print(B.me, "opened", tostring(st.openedCount), "today", tostring(st.today), "| ready attr", tostring(game.Players.LocalPlayer:GetAttribute("AdventReady")), "| pet auto", tostring(T.pet.auto), "|", table.concat(L, " / "):sub(1, 400))
