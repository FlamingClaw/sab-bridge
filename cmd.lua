--id:1797111857325
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local a, b = RS.Remotes.ElfJobsAction:InvokeServer("state")
print(B.me, tostring(a), HS:JSONEncode(b):sub(1, 3000))
