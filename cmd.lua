--id:1798203492870
--to:all
local D=getgenv().DEADW.d local h=D.hist local a,b=h[1],h[#h] if not b then print(B.me,"none",tostring(D.err)) return end
local ty={} for k,v in pairs(b.ty) do ty[#ty+1]=k.."="..v end
print(B.me,"n",#h,"dead",a.dead,"->",b.dead,"rate/min",math.floor((b.dead-a.dead)/math.max(1,b.t-a.t)*600)/10,"len",b.len,"heap",math.floor(collectgarbage("count")/1024),table.concat(ty," "))
local l={} for k,v in pairs(b.env) do l[#l+1]={v,k,v-(a.env[k] or 0)} end table.sort(l,function(x,y) return x[1]>y[1] end) for i=1,math.min(12,#l) do print("   ",l[i][1],"+"..l[i][3],l[i][2]) end
