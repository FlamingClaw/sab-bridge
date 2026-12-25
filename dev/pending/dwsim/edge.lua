local VAR=arg[1] local f=io.open("/tmp/dwsim/team.lua") local src=f:read("*a") f:close()
local function grab(name) local a=src:find("\nfunction T%."..name.."%(") local b=src:find("\nend",a) return src:sub(a+1,b+4) end
local o={} for l in src:gmatch("[^\n]+") do if l:match("^T%.DW_%u+") and not l:match("TIERS") then o[#o+1]=l end end
local code=table.concat(o,"\n").."\n"..grab"derbyWaxSample".."\n"..grab"derbyWaxNeed".."\n"..grab"derbyWaxPlan"
if VAR~="-" then code=dofile(VAR)(code) end
local E=1798250400
local function mk() local W={now=E-4*3600,peers={}} W.T={me="a1",dw={n=0,helped=0},clan={}} W.G={}
 W.T.derbyWaxCan=function() return true end W.T.peers=function() return W.peers end
 assert(load("local T,G,os=... "..code))(W.T,W.G,{time=function() return W.now end}) return W end
local function feed(W,mins,own,ow,g,gr,opt) for m=0,mins do W.now=W.now+60 local st={{id="l",s=g+50000},{id="b",s=g+gr*m},{id="c",s=1000}}
  if not (opt and opt.nome) then st[#st+1]={me=true,s=own+ow*m} end
  W.T.clan.derby={endsAt=E,up=2,over=opt and opt.over or false,score=own+ow*m,standings=st}
  if opt and opt.each then opt.each(W,m) end
  W.n,W.why=W.T.derbyWaxPlan() end end
local function p(l,W) print(l,W.n,W.why) end
local W=mk() feed(W,60,100000,200,130000,200) p("30k short",W)
W.T.dw.n=8 W.T.clan.derby.standings={} W.now=W.now+120 W.n,W.why=W.T.derbyWaxPlan() p("on, one empty list",W)
W.T.clan.derby.standings=nil W.now=W.now+120 W.n,W.why=W.T.derbyWaxPlan() p("on, nil list",W)
W=mk() feed(W,60,100000,200,130000,200,{nome=true}) p("own row absent",W)
W.T.clan.derby.over=true W.n,W.why=W.T.derbyWaxPlan() p("over",W)
W.T.clan.derby={endsAt=E+604800,up=2,over=false,score=0,standings={{me=true,s=0}}} W.now=E+30 W.n,W.why=W.T.derbyWaxPlan() p("new week",W) print("samples",#W.G.SAB_DERBYHIST.list)
W=mk() feed(W,20,100000,200,130000,200) W.now=E+20 W.n,W.why=W.T.derbyWaxPlan() p("ended, old state",W)
-- peer blinks not-fresh for one minute: real pace 200/min with 100/min of it from waxes, goal level
for _,bl in ipairs{false,true} do W=mk() W.T.dw.n=3 feed(W,80,100000,200,103000,100,{each=function(W,m) W.peers={{name="a2",role="alt",fresh=not(bl and m>0 and m%25==0),dwcan="true",dwh=500+(100*m)//12}} end})
 local l=W.G.SAB_DERBYHIST.list local w=0 for i=2,#l do w=w+math.max(0,l[i].w-l[i-1].w) end p("peer blink "..tostring(bl).." counted "..w.." (true ~7800)",W) end
