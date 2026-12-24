--id:1798153918505
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local R=game:GetService("ReplicatedStorage").Remotes local n,buy=0,0
local c=R.SquishyRollAnimation.OnClientEvent:Connect(function() n=n+1 end)
local f,t0=0,os.clock() local h=game:GetService("RunService").RenderStepped:Connect(function() f=f+1 end)
local d0=tonumber(T.clan.derbyMine) or 0
task.wait(110) c:Disconnect() h:Disconnect() local dt=os.clock()-t0
print(B.me,"v"..T.version,("rolls/min %.1f"):format(n*60/dt),("fps %.1f"):format(f/dt),"camp",tostring(workspace:FindFirstChild("NightSeats")~=nil),"free",T.freeStations and T.freeStations() or "?","heap",math.floor(gcinfo()/1024),"mode",tostring(T.mode):sub(1,60))
