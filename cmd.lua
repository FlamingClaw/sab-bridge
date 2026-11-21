--id:1795290504184
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
for n = 19, 24 do
  if (LP:GetAttribute("WaxStations") or 0) >= n then continue end
  local ok, a, b = pcall(function() return R.BuyWax:InvokeServer(n) end)
  task.wait(1)
  print("station", n, ok, a, b, "| stations", LP:GetAttribute("WaxStations"))
  if not (ok and a ~= false) then break end
end
print("cash", LP.leaderstats.Money.Value)
