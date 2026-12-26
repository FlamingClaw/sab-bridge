--id:1798276701153
--to:all
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local TM=SAB.TM
local t0,p0=os.clock(),T.dp.pulls local rolls,n,held,blkH,blkP,idle=0,0,0,0,0,0 local cur,mis,misMax,misAt={},0,0,nil local gift={} local by={} local gaps,lastR,maxGap={},os.clock(),0
local wax0=LP:GetAttribute("WaxingCount") local heldFree,hfMax,hfAt=0,0,nil local inc={}
local c=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function() rolls=rolls+1 local x=os.clock() maxGap=math.max(maxGap,x-lastR) lastR=x end)
while os.clock()-t0<135 do n=n+1 local h=LP:GetAttribute("SquishyEquipped") if h=="" then h=nil end local f,real=T.freeStations() local w=T.rollWanted(h~=nil)
 if h then held=held+1 if real>0 then heldFree=heldFree+1 hfAt=hfAt or os.clock() hfMax=math.max(hfMax,os.clock()-hfAt) else hfAt=nil end else hfAt=nil end
 if w then local k if h then blkH=blkH+1 k="hold "..h.."/pad "..tostring(w) elseif real<=0 then blkP=blkP+1 k="pad "..tostring(w) else k="buying "..tostring(w) end by[k]=(by[k] or 0)+1 end
 cur[TM.cur or "nil"]=(cur[TM.cur or "nil"] or 0)+1
 if TM.want~="" and TM.cur~=TM.want then mis=mis+1 misAt=misAt or os.clock() misMax=math.max(misMax,os.clock()-misAt) else misAt=nil end
 local g=tostring(LP:GetAttribute("GuildPetGifts") or "") for _,k in ipairs({"socialIncome","socialLuck","socialWax"}) do if g:find(k,1,true) then gift[k]=(gift[k] or 0)+1 end end
 task.wait(0.25) end c:Disconnect()
local function sh(t,s) local o={} for k,v in pairs(t) do o[#o+1]=k.." "..(s and math.floor(v/n*1000)/10 .."%" or ("%.0fs"):format(v/n*135)) end table.sort(o) return table.concat(o,"; ") end
print(B.me,os.date("%H:%M:%S"),"rolls/min",("%.1f"):format(rolls/2.25),"pulls",T.dp.pulls-p0,"longest gap",("%.1fs"):format(maxGap),"held",math.floor(held/n*100).."%","held w/ free st",math.floor(heldFree/n*100).."% max",("%.1fs"):format(hfMax),"blk hold",blkH,"blk pad",blkP,"of",n)
print("  wax",wax0,"->",LP:GetAttribute("WaxingCount"),"| team time",sh(cur,1),"| cur~=want",mis,"max",("%.1fs"):format(misMax),"| gifts seen",sh(gift,1),"| pad",sh(by):sub(1,260))
print("  CHURN log",#SAB.logAll) for i=1,#SAB.logAll do print("   ",tostring(SAB.logAll[i]):sub(1,130)) end
