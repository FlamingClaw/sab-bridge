--id:1798152883428
--to:Trashgame6o9o,PINKYSAYSG
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local p=SAB.QX.lever() local RS=game:GetService("RunService")
local en,dis,cyc,on,last={}, {},0,p.Enabled,os.clock()
local t0=os.clock() while os.clock()-t0<40 do RS.Heartbeat:Wait() if p.Enabled~=on then local n=os.clock() if on then en[#en+1]=n-last else dis[#dis+1]=n-last end on=p.Enabled last=n end end
local function av(t) local s=0 for _,x in ipairs(t) do s=s+x end return #t>0 and s/#t or 0 end
print(B.me,"v"..T.version,"cycles",#dis,("lever ready %.2f s, cooling %.2f s"):format(av(en),av(dis)),"asked",tostring(SAB.QX.asked),"nextAt",tostring(T.dp.nextAt and math.floor((T.dp.nextAt-os.clock())*10)/10))
