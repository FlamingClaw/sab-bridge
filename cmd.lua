--id:1798405978629
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM print(B.me,"server",tostring(T.serverKind()),"players",#game.Players:GetPlayers(),"place v",game.PlaceVersion,"fps",math.floor(workspace:GetRealPhysicsFPS()),"up",math.floor(workspace.DistributedGameTime/60).." min") local s=readfile("SAB/stats/"..B.me..".csv") local L=s:split("\n") local p for i=2,#L do local t=tonumber(L[i]:match("^(%d+)")) if t then if p and t-p>900 and t>os.time()-9000 then print("   gap",os.date("!%H:%M",p-21600),"->",os.date("!%H:%M",t-21600)) end p=t end end
for i=0,5 do local l=T.log[#T.log-i] if l then print("    ",tostring(l):sub(1,120)) end end
