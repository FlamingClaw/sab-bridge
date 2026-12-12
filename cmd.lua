--id:1797104472026
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage") local LP = game.Players.LocalPlayer local T = getgenv().SAB_TEAM
T.elf.at = os.clock() + 1e6 -- pause the team's tries while probing
local a, b = RS.Remotes.ElfJobsAction:InvokeServer("start")
print(B.me, "start ->", tostring(a), tostring(b), "| giftsFlag", tostring(RS:GetAttribute("ChristmasGiftsGiven")), "wrap.at", math.floor(T.wrap.at - os.clock()), "held", tostring(LP:GetAttribute("SquishyEquipped")), "camp", tostring(T.campFirst))
