--id:1795679604451
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage")
local PI = require(RS.Modules.PlotInfo)
local SS = require(RS.Modules.StackSlots)
local LP = game:GetService("Players").LocalPlayer
print("PlotInfo:", B.ser(PI, 4, 80))
print("StackSlots packs:", B.ser(SS.packs, 3, 40))
print("next pack for", LP:GetAttribute("StackPacks"), ":", B.ser(SS.getNextPack(tonumber(LP:GetAttribute("StackPacks")) or 0), 2))
for f = 1, 4 do print("allowed packs floor", f, SS.getAllowedPacks(f)) end
print(B.me, "MoneyValue", LP:FindFirstChild("MoneyValue") and LP.MoneyValue.Value, "| plot FloorsUnlocked", getgenv().SAB.S.plot:GetAttribute("FloorsUnlocked"), "| StackPacks", LP:GetAttribute("StackPacks"))
