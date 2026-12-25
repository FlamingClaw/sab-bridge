--id:1798206698544
--to:all
local G=getgenv() local S,T=G.SAB,G.SAB_TEAM local LP=game.Players.LocalPlayer
local ok,d=pcall(function() return T.derbyPullOn() end) local p=LP:GetAttribute("PetPullCount")
print(B.me,"alive",S and S.S and S.S.alive,"derbyPullOn",ok,d,"step",T.stepName,"equipped",LP:GetAttribute("SquishyEquipped"),"stop",tostring(T.userStop and T.userStop.on or T.userStopped),"loadedAt ago",math.floor(os.clock()-(T.loadedAt or 0)))
local l=T.log or {} for i=math.max(1,#l-6),#l do print("   ",tostring(l[i]):sub(1,170)) end
task.wait(25) print("  pulls in 25 s",LP:GetAttribute("PetPullCount")-p)
