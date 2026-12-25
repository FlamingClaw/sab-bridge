local VAR=arg[1]
local f=io.open("/tmp/dwsim/team.lua") local src=f:read("*a") f:close()
local function grab(name) local a=src:find("\nfunction T%."..name.."%(") local b=src:find("\nend",a) return src:sub(a+1,b+4) end
local o={} for l in src:gmatch("[^\n]+") do if l:match("^T%.DW_%u+") and not l:match("TIERS") then o[#o+1]=l end end
local code=table.concat(o,"\n").."\n"..grab"derbyWaxSample".."\n"..grab"derbyWaxNeed"
if VAR~="-" then code=dofile(VAR)(code) end
local T,G={},{} assert(load("local T,G,os=... "..code))(T,G,os)
local E=1798250400
for _,own in ipairs{200,230,260,120,60,20} do for _,rr in ipairs{{30,1},{45,12}} do
 G.SAB_DERBYHIST=nil local now=E-5.217*3600 local H
 for t=-5400,0,120 do local m=t/60 local function g(n,id,s,r) return {nm=n,id=id,s=s+r*m} end
  H=T.derbyWaxSample({endsAt=E,score=290561+own*m,standings={g("L","l",310829,rr[1]),g("B","b",293466,rr[2]),{me=true,s=290561+own*m},g("D","d",220953,14)}},now+t,0) end
 print(own,rr[1],rr[2],T.derbyWaxNeed({endsAt=E,up=2},H,now,5,false))
end end
