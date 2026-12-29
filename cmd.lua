--id:1798522728408
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local SEC=300
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local St=game:GetService("Stats") local RS=game:GetService("ReplicatedStorage")
local C=S.CFG
local function srv() return workspace:GetServerTimeNow() end
local function mem() local o={} for _,t in ipairs({"Internal","LuaHeap","Instances","GraphicsTexture","Sounds","Gui","BaseParts","Signals"}) do pcall(function() o[#o+1]=t.."="..math.floor(St:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[t])) end) end return table.concat(o,",") end
local function hc(s) local n=0 for _ in tostring(s or ""):gmatch("%d+") do n=n+1 end return n end
local m0,p0,hx0,hc0,at0=mem(),T.dp.pulls,S.HX.n,S.HX.calls,os.time()
local rolls,rollN=0,{}
local c=RS.Remotes.SquishyRollAnimation.OnClientEvent:Connect(function() rolls=rolls+1 end)
local ids,done={},{} local first=true
local freeSum,freeMax,free5,n,eff0=0,0,{},0,0
local idle={} local held={} local heldN,lastH=0,nil local pads={} local stat={}
local FNmin,FNsum=99,0
local t0=os.clock() local nf=0
while os.clock()-t0<SEC do
 n=n+1
 local eff,real=T.freeStations() freeSum=freeSum+real if real>freeMax then freeMax=real end if real==0 then eff0=eff0+1 end
 if n%5==1 then free5[#free5+1]=real end
 local h=LP:GetAttribute("SquishyEquipped") if h=="" then h=nil end
 local pn=T.padName()
 if h~=lastH then if h then heldN=heldN+1 end lastH=h end
 if h then held[h]=(held[h] or 0)+1 end
 if real>0 then local w
   if h then w="hold:"..h:gsub("Butter$","") elseif S.S.running~=true then w="stopped" elseif pn and (C.Targets or {})[(pn:lower():gsub("butter$",""):gsub("%W",""))] then w="wanted on pad" elseif T.dw.want~=true then w="want=false" else w="rolling for one" end
   idle[w]=(idle[w] or 0)+real end
 local fn=0
 for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do
  if st:GetAttribute("HasSquishy") then
   local id=tostring(st:GetAttribute("PourId") or "")
   local nm=T.waxName(st)
   if nm and nm:find("FireNoodles") then fn=fn+1 end
   if id~="" and nm then
    local e=ids[id]
    if not e then e={n=nm,t=os.clock()-t0,old=first,left0=(st:GetAttribute("PourEnd") or 0)-srv(),leg=T.maybeDerbyWax(nm)} ids[id]=e nf=nf+1 end
    e.last=os.clock()-t0 e.long=st:GetAttribute("PourLong") local k=hc(st:GetAttribute("Helpers")) if k>(e.h or 0) then e.h=k if k>=3 and not e.full then e.full=os.clock()-t0-e.t end end
   end
  end
 end
 FNsum=FNsum+fn if fn<FNmin then FNmin=fn end
 first=false
 task.wait(1)
end
c:Disconnect()
local el=os.clock()-t0
print(B.me,"n",n,"rolls/min",("%.1f"):format(rolls/el*60),"pulls",T.dp.pulls-p0,"helps given",S.HX.n-hx0,"calls",S.HX.calls-hc0,"free avg",("%.2f"):format(freeSum/n),"max",freeMax,"none free",math.floor(eff0/n*100).."%","FN avg",("%.1f"):format(FNsum/n),"min",FNmin,"dw",T.dw.live.."/"..T.dw.n,"base",tostring(T.dw.base),"tier",T.dw.tier,"team",tostring(S.TM.cur))
print("free/5s",table.concat(free5,""))
local o={} for k,v in pairs(idle) do o[#o+1]=k.."="..v.."s" end print("idle why",table.concat(o," ")) o={} for k,v in pairs(held) do o[#o+1]=k.."="..v.."s" end print("held",heldN,table.concat(o," "))
local leg={new=0,ended=0,h3=0,long=0,short=0,lt3=0,fullT=0,dur={},left={}}
local names={}
for id,e in pairs(ids) do local gone=e.last<el-4
 if e.leg then if not e.old then leg.new=leg.new+1 names[e.n]=(names[e.n] or 0)+1 leg.left[#leg.left+1]=math.floor(e.left0) if e.long==true then leg.long=leg.long+1 else leg.short=leg.short+1 end if e.full then leg.fullN=(leg.fullN or 0)+1 leg.fullT=leg.fullT+e.full end if gone then leg.dur[#leg.dur+1]=math.floor(e.last-e.t) end end
  if gone then leg.ended=leg.ended+1 if (e.h or 0)>=3 then leg.h3=leg.h3+1 else leg.lt3=leg.lt3+1 end end
 elseif not e.old then names["*"..e.n]=(names["*"..e.n] or 0)+1 end end
table.sort(leg.left) table.sort(leg.dur)
o={} for k,v in pairs(names) do o[#o+1]=k:gsub("Butter$","").."="..v end
print("derby waxes placed",leg.new,"long",leg.long,"notlong",leg.short,"ended",leg.ended,"with3+",leg.h3,"less",leg.lt3,"avg s to 3 helps",leg.fullN and ("%.1f"):format(leg.fullT/leg.fullN),"of",tostring(leg.fullN),"left at place",table.concat(leg.left,","),"|",table.concat(o," "))
print("mem",m0,"->",mem(),"lua",math.floor(gcinfo()/1024))
local L=S.S.logAll or {} for i=math.max(1,#L-24),#L do local l=L[i] l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) print("L",l:sub(1,140)) end
for i=math.max(1,#T.log-8),#T.log do print("t",tostring(T.log[i]):sub(1,160)) end
