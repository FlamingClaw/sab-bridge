--id:1795680471204
--to:all
local T = getgenv().SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
print(B.me, "v" .. T.version, "| stations", LP:GetAttribute("WaxStations"), "| floors", getgenv().SAB.S.plot:GetAttribute("FloorsUnlocked"), "| packs", LP:GetAttribute("StackPacks"), "| stack cap", LP:GetAttribute("StackCapacity"), "| upgrades", T.up.bought, T.up.msg)
for i = #T.log, math.max(1, #T.log - 30), -1 do if T.log[i]:find("UP") or T.log[i]:find("daily") then print("  ", T.log[i]) end end
