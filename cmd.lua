--id:1797103911527
--to:o_oFlame3,trashgame6o9
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local a, b = RS.Remotes.ElfJobsAction:InvokeServer("state")
print(B.me, tostring(a), HS:JSONEncode(b):sub(1, 3000))
