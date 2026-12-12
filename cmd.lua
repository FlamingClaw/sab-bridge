--id:1797104484809
--to:trashgame6o9,PINKYSAYSG
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local a, b = RS.Remotes.ElfJobsAction:InvokeServer("state")
print(B.me, tostring(a), HS:JSONEncode(b):sub(1, 3000))
