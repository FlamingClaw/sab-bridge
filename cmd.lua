--id:1798153258530
--to:o_oFlame3,FlamedYou2,Trashgame6o9o
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local R=game:GetService("ReplicatedStorage").Remotes local n=0
local c=R.SquishyRollAnimation.OnClientEvent:Connect(function() n=n+1 end)
local t0=os.clock() task.wait(120) c:Disconnect()
print(B.me,"v"..T.version,("rolls/min %.1f"):format(n*60/(os.clock()-t0)),"fire",tostring(workspace:FindFirstChild("NightSeats")~=nil),"seated",tostring(SAB.CF.seat()~=nil),"paused",tostring(LP:GetAttribute("AutoRollPaused")),"bonus",tostring(LP:GetAttribute("CampfireBonus") or workspace:GetAttribute("CampfireBonus")),"rules",tostring(LP:GetAttribute("AutoRollRules")):sub(1,90),"boostEnds",tostring((LP:GetAttribute("DailyBoostEndsAt") or 0)>workspace:GetServerTimeNow()))
