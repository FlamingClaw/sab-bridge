-- usage: texlua sim.lua <variant file|-> <seeds> <robust 0/1> [startHours] [onlyScenario]
local VAR, SEEDS, ROB, SH, ONLY = arg[1], tonumber(arg[2]), arg[3]=="1", tonumber(arg[4] or 9), arg[5]
local f=io.open("/tmp/dwsim/team.lua") local src=f:read("*a") f:close()
local function grab(name) local a=src:find("\nfunction T%."..name.."%(") assert(a,name) local b=src:find("\nend",a) return src:sub(a+1,b+4) end
local function const() local o={} for l in src:gmatch("[^\n]+") do if l:match("^T%.DW_%u+") and not l:match("TIERS") then o[#o+1]=l end end return table.concat(o,"\n") end
local code=const().."\n"..grab"derbyWaxSample".."\n"..grab"derbyWaxNeed".."\n"..grab"derbyWaxPlan".."\n"..grab"derbyWax"
if VAR~="-" then code=dofile(VAR)(code) end
local PRE=[[local T,G,os,LP,freeStations,note,key,BEST=... ]]
local chunk=assert(load(PRE..code,"dw","t",setmetatable({},{__index=_G})))
local DT=30
local rnd=math.random
local function gauss() return math.sqrt(-2*math.log(1-rnd()))*math.cos(2*math.pi*rnd()) end
local function ar(n,sd,tau) local a=math.exp(-DT/tau) local x=gauss()*sd local o={} for i=1,n do x=a*x+math.sqrt(1-a*a)*sd*gauss() o[i]=math.max(0.05,1+x) end return o end
local END=1798250400 -- an endsAt
local function world(sc,seed)
  math.randomseed(seed*7919+13)
  local N=math.floor(SH*3600/DT)
  local own,rv={},{}
  local rate=200+70*rnd() local x=ar(N,.12,1800) local ph=rnd(0,3599)
  local slow={} for h=0,40 do slow[h]=rnd()<.1 and .6 or 1 end
  for i=1,N do local s=i*DT local camp=((s+ph)%3600)<480 and .4 or 1 own[i]=rate/60*DT*x[i]*camp*slow[math.floor((s+ph)/3600)] end
  local nr=8
  for j=1,nr do
    local r=j<=2 and (sc.rr and sc.rr[1]+rnd()*(sc.rr[2]-sc.rr[1]) or 10+rnd()*150) or rnd()*40
    local y=ar(N,.35,3600) local o={}
    local act=1
    for i=1,N do if rnd()<DT/7200 then act=rnd()<.3 and .2 or 1 end o[i]=r/60*DT*y[i]*act end
    if j==2 and sc.sprint then local st=N-math.floor((sc.sprint[1]+rnd()*(sc.sprint[2]-sc.sprint[1]))*3600/DT)
      local e=(sc.sprint[3]+rnd()*(sc.sprint[4]-sc.sprint[3]))/60*DT for i=math.max(1,st),N do o[i]=o[i]+e*y[i] end end
    rv[j]=o end
  -- levels: rival 2 = the goal guild (2nd of the others at the end), margin M of never-on
  local so=0 for i=1,N do so=so+own[i] end
  local start=290000-so*.5
  local M=sc.m[1]+rnd()*(sc.m[2]-sc.m[1])
  local lv={} local sum={} for j=1,nr do local s=0 for i=1,N do s=s+rv[j][i] end sum[j]=s end
  lv[2]=start+so-M-sum[2]
  lv[1]=start+so-M+3000+rnd()*40000-sum[1]
  for j=3,nr do lv[j]=start+so-M-(5000+rnd()*150000)-sum[j] end
  return {N=N,own=own,rv=rv,lv=lv,start=start,M=M,nr=nr}
end
local names={"a1","a2","a3","a4","a5"}
local function run(w,mode,seed) -- mode: nil policy | number: constant N from 6h
  math.randomseed(seed*104729+7)
  local N=w.N local clock=1000
  local A={}
  local function mk(a,keepG)
    if not keepG then a.G={SAB_TEAM_PEERCACHE=false} end
    a.T={role="alt",clan=a.clan or {inClan=true},dw={n=0,ids={},seen=0,placed=0,helped=0,tier=1,bad=0,msg="off",why="",at=-1e9},DW_TIERS={{rar="Legendary",keys={}}}}
    local T=a.T
    T.derbyWaxCan=function() if a.cant and a.cant>clock then return false,"stack" end return true end
    T.derbyWaxLive=function() return a.act end T.derbyWaxCount=function() end
    T.derbyWaxKeys=function() return {} end T.isDerbyWax=function() return false end T.userStop=function() return false end
    T.peers=function() local o={{name="main",role="main",fresh=true}} for _,b in ipairs(A) do if b~=a then o[#o+1]={name=b.name,role="alt",fresh=b.gone<=clock,dwcan=tostring(b.pub.can),dwh=b.pub.h,dw=b.pub.n} end end return o end
    chunk(T,a.G,{clock=function() return clock end,time=function() return a.now end},{GetAttribute=function() return 24 end},function() return 1,1 end,function() end,function(x) return x end,nil)
  end
  for i,nm in ipairs(names) do local a={name=nm,act=0,gone=0,pub={can=true,h=0,n=0},off=rnd(-20,20),acc=0,poll=rnd(0,1),ons=0,flips=0} A[i]=a mk(a) end
  local own=w.start local r={} for j=1,w.nr do r[j]=w.lv[j] end
  local list=nil local miss=0
  local sh,onh,early,firstOn=0,0,0,nil
  for i=1,N do
    clock=clock+DT local left=(N-i)*DT local srv=END-left
    for j=1,w.nr do r[j]=r[j]+w.rv[j][i] end
    own=own+w.own[i]
    if i%4==0 or not list then local L={} for j=1,w.nr do L[j]={id="g"..j,nm="G"..j,s=math.floor(r[j])} end L[#L+1]={id="me",me=true,s=math.floor(own)}
      table.sort(L,function(x,y) return x.s>y.s end) while #L>6 do table.remove(L) end list=L end
    if ROB and miss<=0 and rnd()<DT/3600*.7 then miss=rnd(2,8) end
    miss=miss-1
    for _,a in ipairs(A) do
      a.now=srv+a.off
      if ROB then
        if a.gone<=clock then local q=rnd() if q<DT/(3*3600) then a.gone=clock+rnd(1,2)*DT mk(a,true) elseif q<DT/(3*3600)+DT/(8*3600) then a.gone=clock+rnd(4,10)*DT a.clan=nil mk(a,false) elseif q<DT/(3*3600)*2 then a.gone=clock+rnd(1,3)*DT a.blip=true end end
      end
      local T=a.T
      if (i+a.poll)%2==0 then T.clan.derby={endsAt=END,up=2,over=false,score=math.floor(own),standings=miss>0 and (i%3==0 and {} or nil) or list} a.clan=T.clan end
      local n
      if mode then n=left<=6*3600 and mode or 0
      elseif a.gone<=clock or a.blip then if a.gone<=clock then a.blip=nil end
        local ok,e=pcall(T.derbyWax,{Targets={},WaxOk={}},"") if not ok then error(e) end n=T.dw.n
        if T.dw.err then error(T.dw.err) end
        if n>0 and not a.was then a.ons=a.ons+1 end if (n>0)~=(a.was or false) then a.flips=a.flips+1 end a.was=n>0
      else n=0 end
      if n==0 and a.gone>clock and not mode then n=a.act end
      -- stations
      if a.act>n then a.act=n end
      if a.act<n and rnd()<(24-a.act)/3/3600*DT then a.act=a.act+1 end
      if left<=0 then a.act=0 end
      for _=1,a.act do if rnd()<DT/330 then own=own+36 T.dw.helped=T.dw.helped+3 end end
      own=own-a.act*2*DT/60*(1)
      sh=sh+a.act*DT/3600
      if n>0 then onh=onh+DT/3600/5 firstOn=firstOn or left/3600 end
      if a.gone<=clock then a.pub={can=T.dw.can,h=T.dw.helped,n=T.dw.n} end
    end
  end
  local above=0 for j=1,w.nr do if r[j]>=own then above=above+1 end end
  local g={} for j=1,w.nr do g[j]=r[j] end table.sort(g,function(x,y) return x>y end)
  local ons=0 for _,a in ipairs(A) do ons=ons+a.ons/5 end
  return {top=above<2,mar=own-g[2],sh=sh,onh=onh,ons=ons,first=firstOn}
end
local S={
 {"safe+15k..60k",m={15000,60000}},
 {"safe+5k..15k",m={5000,15000}},
 {"ahead 0..3k",m={0,3000}},
 {"short 0..3k",m={-3000,0}},
 {"short 3..15k",m={-15000,-3000}},
 {"short 15..35k",m={-35000,-15000}},
 {"short 35..55k",m={-55000,-35000}},
 {"lost 90..150k",m={-150000,-90000}},
 {"sprint,short 0..10k",m={-10000,0},sprint={1,2,100,250}},
 {"sprint,ahead 0..10k",m={0,10000},sprint={1,2,100,250}},
 {"like today",m={40000,75000},rr={1,12}},
}
print(("%-22s %5s %5s %5s | %6s %6s %6s %5s %6s %6s | %7s"):format("scenario","never","max8","POL","onRuns","on h","st-h","ons","first","margin","savable missed"))
local tot={sav=0,miss=0}
for si,sc in ipairs(S) do if not ONLY or tostring(si)==ONLY then
  local c={nv=0,mx=0,p=0,onr=0,onh=0,sh=0,ons=0,first=0,nf=0,mar=0,sav=0,miss=0,hurt=0}
  for s=1,SEEDS do
    local seed=si*10000+s+5000
    local w=world(sc,seed)
    local a=w.M>0 local b=run(w,8,seed) local p=run(w,nil,seed)
    if a then c.nv=c.nv+1 end if b.top then c.mx=c.mx+1 end if p.top then c.p=c.p+1 end
    if p.onh>0 then c.onr=c.onr+1 c.first=c.first+p.first c.nf=c.nf+1 end
    c.onh=c.onh+p.onh c.sh=c.sh+p.sh c.ons=c.ons+p.ons c.mar=c.mar+p.mar
    if not a and b.top then c.sav=c.sav+1 if not p.top then c.miss=c.miss+1 end end
    if a and not p.top then c.hurt=c.hurt+1 end
  end
  local n=SEEDS
  print(("%-22s %4.0f%% %4.0f%% %4.0f%% | %5.0f%% %6.2f %6.1f %5.2f %6.2f %6.0f | %d of %d  hurt %d"):format(sc[1],c.nv/n*100,c.mx/n*100,c.p/n*100,c.onr/n*100,c.onh/n,c.sh/n,c.ons/n,c.nf>0 and c.first/c.nf or 0,c.mar/n,c.miss,c.sav,c.hurt))
  tot.sav=tot.sav+c.sav tot.miss=tot.miss+c.miss
end end
print("missed total",tot.miss,"of",tot.sav)
