--id:1795410606728
local SAB = getgenv().SAB
local plr = game.Players.LocalPlayer
local ok, r = pcall(function() return SAB.IX.rulesNow() end)
print("AR rules wanted:", ok and tostring(r) or ("err " .. tostring(r)))
local a = {} for k, v in pairs(plr:GetAttributes()) do local n = tostring(k) if n:find("AutoRoll") then a[#a + 1] = n .. "=" .. tostring(v):sub(1, 120) end end
print("player AR attrs:", table.concat(a, " | "))
local r0 = SAB.S.rolls or SAB.EV and SAB.EV.rolls
task.wait(20)
print("rolls seen", tostring(r0), "->", tostring(SAB.S.rolls or (SAB.EV and SAB.EV.rolls)))
for i = math.max(1, #SAB.logAll - 8), #SAB.logAll do print(SAB.logAll[i]) end
