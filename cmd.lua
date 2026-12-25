--id:1798207024242
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
getgenv().SAB_TEAM_FASTPULL=false
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local n=0 local c=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function() n=n+1 end) task.wait(25) c:Disconnect()
print(B.me,"rolls in 25s",n,"held",tostring(LP:GetAttribute("SquishyEquipped")),"free",24-(LP:GetAttribute("WaxingCount") or 0),"fire",tostring(workspace:FindFirstChild("NightSeats")~=nil),"run",tostring(SAB.S.running),"mode",tostring(T.mode):sub(1,60))
