--id:1798524908640
--to:PINKYSAYSG,Lightning_God121,Trashgame6o9o,FlamedYou2
local S=getgenv().SAB local LP=game.Players.LocalPlayer
-- hands full -> station taken, watched for 150 s
local t0,sum,n,mx=nil,0,0,0 local W=LP:GetAttribute("WaxingCount") local st=os.clock() local rolls0=LP:GetAttribute("PetPullCount") or 0
while os.clock()-st<150 do local h=LP:GetAttribute("SquishyEquipped") if h and h~="" then t0=t0 or os.clock() elseif t0 then local d=os.clock()-t0 sum=sum+d n=n+1 mx=math.max(mx,d) t0=nil end task.wait(0.03) end
print(B.me,"butter in hand: n",n,"avg",string.format("%.2f",n>0 and sum/n or 0),"max",string.format("%.1f",mx),"pulls/min",string.format("%.1f",((LP:GetAttribute("PetPullCount") or 0)-rolls0)/2.5))
