--id:1796945955247
--to:GrayHairedFairy,SeatOnMyPickle,YourSeniorPapi,autofarmcash0
-- (Dec 10, the user: "U can give butters to alt and sell the butter so they have money to max out the
-- base ... a temporary thing to help max bases" - a one-off, not in CHURN / team.lua.) On a NEW account:
-- sell the butter in hand (never a Limited), then buy stations / floors / stack packs while the cash lasts.
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local out = {}
local held = LP:GetAttribute("SquishyEquipped")
local m0 = LP.MoneyValue.Value
if held and held ~= "" and not SAB.IX.isLimited(held) then
  SAB.S.running = false
  task.wait(0.3)
  pcall(function() RS.Remotes.SellSquishy:FireServer() end)
  local t0 = os.clock()
  repeat task.wait(0.2) until not LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
  out[#out + 1] = ("sold %s: +%.3g"):format(held, LP.MoneyValue.Value - m0)
end
local before = LP:GetAttribute("WaxStations")
for i = 1, 60 do
  T.up.at = 0
  local b0 = T.up.bought
  pcall(T.upgrades)
  if T.up.bought == b0 then break end
  task.wait(1.5)
end
SAB.S.running = true
out[#out + 1] = ("stations %s -> %s, floors %s, packs %s, cash %.3g, upgrades: %s"):format(tostring(before), tostring(LP:GetAttribute("WaxStations")),
  tostring(SAB.S.plot:GetAttribute("FloorsUnlocked")), tostring(LP:GetAttribute("StackPacks")), LP.MoneyValue.Value, tostring(T.up.msg))
print(B.me, table.concat(out, " | "))
