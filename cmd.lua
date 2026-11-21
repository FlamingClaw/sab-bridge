--id:1795290475472
local B = ...
local RS = game.ReplicatedStorage
local LP = game.Players.LocalPlayer
local R = RS.Remotes
local SAB = getgenv().SAB
local plot = SAB.S.plot
print("cash", LP.leaderstats.Money.Value, "| floors", plot:GetAttribute("FloorsUnlocked"), "| packs", LP:GetAttribute("StackPacks"), "| live", RS:GetAttribute("StackRaiseLive"), workspace:GetAttribute("StackRaiseLive"))
if (plot:GetAttribute("FloorsUnlocked") or 0) < 4 then
  local ok, a, b = pcall(function() return R.BuyFloor:InvokeServer() end)
  print("BuyFloor:", ok, a, b) task.wait(2)
  print("floors now", plot:GetAttribute("FloorsUnlocked"))
end
for i = 1, 11 do
  if (LP:GetAttribute("StackPacks") or 0) >= 10 then break end
  local ok, a, b = pcall(function() return R.BuyStackSlots:InvokeServer() end)
  task.wait(1.2)
  print("pack", i, ok, a, b, "| packs", LP:GetAttribute("StackPacks"), "cap", LP:GetAttribute("StackCapacity"))
  if not (ok and a) then break end
end
print("cash after", LP.leaderstats.Money.Value, "| WaxStations attr", LP:GetAttribute("WaxStations"))
local WP = require(RS.Modules.WaxPrices) print("wax prices:", B.ser(WP, 2, 40))
local n, names = 0, {} for _, st in ipairs(plot.WaxStations:GetChildren()) do n = n + 1 names[#names + 1] = st.Name end print("station models", n, table.concat(names, ","))
