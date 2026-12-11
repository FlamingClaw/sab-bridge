--id:1796955695850
--to:Trashgame6o9o
local TS = game:GetService("TeleportService")
local LP = game.Players.LocalPlayer
local fails = {}
TS.TeleportInitFailed:Connect(function(p, res, msg) fails[#fails+1] = tostring(res) .. ": " .. tostring(msg) end)
local ok, e = pcall(function() TS:TeleportToPlaceInstance(97201694246494, "f37d40ef-55fd-4f20-b96c-dc4030fa2e23", LP) end)
print(B.me, "TeleportToPlaceInstance call", ok, tostring(e))
task.wait(8)
print(B.me, "after 8 s fails:", table.concat(fails, " | "))
