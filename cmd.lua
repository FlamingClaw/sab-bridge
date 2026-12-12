--id:1797104498918
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local a, b = RS.Remotes.ElfJobsAction:InvokeServer("start")
print(B.me, "start ->", tostring(a), type(b) == "table" and game:GetService("HttpService"):JSONEncode(b):sub(1, 300) or tostring(b))
