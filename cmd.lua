--id:1798230819279
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o,o_oFlame3
local LP=game.Players.LocalPlayer local T=getgenv().SAB_TEAM local t0=os.clock() local idle,n,mx=0,0,0 local g0=T.nGiven
while os.clock()-t0<150 do local w=LP:GetAttribute("WaxingCount") or 24 local f=24-w idle=idle+f n=n+1 if f>mx then mx=f end task.wait(1) end
print(B.me,"avg free stations",("%.2f"):format(idle/n),"most at once",mx)
