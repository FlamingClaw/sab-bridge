--id:1798204552717
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end local R=getgenv().MEMINST
local function top(t,n) local l={} local s=0 for k,v in pairs(t) do l[#l+1]={v,k} s=s+v end table.sort(l,function(a,b) return a[1]>b[1] end) local o={} for i=1,math.min(n,#l) do o[#o+1]=l[i][2].."="..l[i][1] end return s.." : "..table.concat(o,"  ") end
print(R.done,"by root",top(R.own,34)) print("by class",top(R.cls,50)) print("nil",type(getnilinstances)=="function" and #getnilinstances())
