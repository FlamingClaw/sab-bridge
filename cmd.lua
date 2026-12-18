--id:1797560680146
--to:trashgame6o9
local SWt = getgenv().SaveWatch
print(B.me, "alive", tostring(SWt and SWt.alive), "| log", SWt and #SWt.log, "| mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
for i = 1, math.min(#SWt.log, 15) do print(B.me, "  ", SWt.log[i]) end
local now = {}
local P = game.Players.LocalPlayer
print(B.me, "MoneyValue now", tostring(P:FindFirstChild("MoneyValue") and P.MoneyValue.Value), "| snap", tostring(SWt.last.values["Player/MoneyValue"]))
