--id:1798152949480
--to:Trashgame6o9o,PINKYSAYSG,FlamedYou2
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local p=SAB.QX.lever() local RS=game:GetService("RunService")
local en,on,last={},p.Enabled,os.clock() local busy={}
local t0=os.clock() local b=""
while os.clock()-t0<70 do RS.Heartbeat:Wait() if on and SAB.S.busy then b=tostring(SAB.S.busyText) end if p.Enabled~=on then local n=os.clock() if on then en[#en+1]=n-last if n-last>0.5 then busy[#busy+1]=("%.1f:%s/%s"):format(n-last,b,tostring(LP:GetAttribute("SquishyEquipped") or "")) end end b="" on=p.Enabled last=n end end
local s={} for _,x in ipairs(en) do s[#s+1]=x end table.sort(s)
print(B.me,"v"..T.version,"pulls",#en,"ready median",("%.2f p25 %.2f p75 %.2f p90 %.2f"):format(s[math.ceil(#s*.5)] or 0,s[math.ceil(#s*.25)] or 0,s[math.ceil(#s*.75)] or 0,s[math.ceil(#s*.9)] or 0),"| long:",table.concat(busy," "):sub(1,400))
