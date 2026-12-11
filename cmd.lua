--id:1796955535668
--to:Trashgame6o9o
local TS = game:GetService("TeleportService")
local LP = game.Players.LocalPlayer
local fails = {}
TS.TeleportInitFailed:Connect(function(p, res, msg) fails[#fails+1] = tostring(res) .. ": " .. tostring(msg) end)
print(B.me, "teleporting into the team's server f37d40ef ...")
local ok, e = pcall(function() TS:TeleportToPlaceInstance(97201694246494, "f37d40ef-55fd-4f20-b96c-dc4030fa2e23", LP) end)
task.wait(12)
print(B.me, "call ok", ok, tostring(e), "fails:", table.concat(fails, " | "))
if #fails > 0 or not ok then
  fails = {}
  local ok2, e2 = pcall(function() TS:Teleport(80959592833753, LP) end)
  task.wait(12)
  print(B.me, "fallback Teleport(main place) ok", ok2, tostring(e2), "fails:", table.concat(fails, " | "))
end
