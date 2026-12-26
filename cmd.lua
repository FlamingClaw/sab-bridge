--id:1798247425461
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o,o_oFlame3
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local function key(n) return (tostring(n):lower():gsub("butter$",""):gsub("%W","")) end
local t0,n,blkH,blkP,held,by=os.clock(),0,0,0,0,{} local p0=T.dp.pulls local rolls=0
local c=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function() rolls=rolls+1 end)
while os.clock()-t0<150 do n=n+1 local h=LP:GetAttribute("SquishyEquipped") if h=="" then h=nil end local pn=T.padName() local w=T.rollWanted() local _,real=T.freeStations()
 if h then held=held+1 end if w then if h then blkH=blkH+1 by["hold "..h.." / pad "..w]=(by["hold "..h.." / pad "..w] or 0)+1 elseif real<=0 then blkP=blkP+1 by["pad "..w]=(by["pad "..w] or 0)+1 end end task.wait(0.25) end c:Disconnect()
local o={} for k,v in pairs(by) do o[#o+1]=k.." "..math.floor(v/4).."s" end table.sort(o)
print(B.me,"rolls/min",("%.1f"):format(rolls/2.5),"hands full",math.floor(held/n*100).."%","BLOCKED holding",math.floor(blkH/n*100).."%","blocked empty, no station",math.floor(blkP/n*100).."%","|",table.concat(o,"; "):sub(1,300))
