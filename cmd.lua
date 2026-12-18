--id:1797559700000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local done=false
task.spawn(function() local ok,r=pcall(R.PetRequest.InvokeServer,R.PetRequest,"wish","TESTNAME") print(B.me,"wish ok",ok) if ok then print(B.me,"ret",B.ser(r,3,15)) end done=true end)
task.wait(8)
print(B.me,"finished?",done)