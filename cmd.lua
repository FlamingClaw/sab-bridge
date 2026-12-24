--id:1798115125687
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB local n,t0=0,os.clock() local c=game:GetService("RunService").RenderStepped:Connect(function() n=n+1 end) task.wait(4) c:Disconnect()
print(B.me,"render fps",math.floor(n/(os.clock()-t0)+.5),"PF.fps",tostring(SAB and SAB.PF.fps),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"mode",tostring(T and T.mode):sub(1,110),"reason",tostring(SAB and SAB.S.reason):sub(1,60),"free",tostring(T and T.freeStations and T.freeStations()))
local k=0 for i=#T.log,1,-1 do if k<6 then k=k+1 print("  ",T.log[i]:sub(1,200)) end end
