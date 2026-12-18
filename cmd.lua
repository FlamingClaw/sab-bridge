--id:1797559800000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local LP=game:GetService("Players").LocalPlayer
local function ar() return tostring(LP:GetAttribute("AutoRollRules")) end
print(B.me,"ar before",ar())
pcall(R.AutoRollAction.FireServer,R.AutoRollAction,"Rules","\255")
task.wait(0.6)
print(B.me,"ar after255",ar())
pcall(R.AutoRollAction.FireServer,R.AutoRollAction,"Rules",workspace)
task.wait(0.6)
print(B.me,"ar afterws",ar())
local done=false
task.spawn(function() local ok,r=pcall(R.PetRequest.InvokeServer,R.PetRequest,"wish","TESTNAME") print(B.me,"wish ok",ok) if ok then print(B.me,"ret",B.ser(r,3,15)) end done=true end)
task.wait(8)
print(B.me,"wish finished?",done)