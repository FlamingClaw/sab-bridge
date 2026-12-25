--id:1798204402645
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end local S=G.MEMS local a,b=S[MEMA or 1],S[#S]
print(B.me,"samples",#S,"busy",tostring(S.busy))
for i,r in ipairs(S) do local ty={} for k,v in pairs(r.ty) do ty[#ty+1]=k.."="..v end print(i,"heapMB",math.floor(r.heap/1024),"n",r.n,table.concat(ty," "),"took",r.done-r.t) end
local function top(f,n) local l={} for k in pairs(b.c) do local v=f(k) if v>0 then l[#l+1]={v,k} end end table.sort(l,function(x,y) return x[1]>y[1] end) for i=1,math.min(n,#l) do local k=l[i][2] print("  ",l[i][1],"KB",math.floor(b.b[k]/1024),"n",b.c[k],"was",a.c[k] or 0,k:sub(1,110)) end end
if #S==1 then print("TOP bytes") top(function(k) return math.floor(b.b[k]/1024) end,45) print("THREADS") top(function(k) return k:sub(1,1)=="T" and b.c[k] or 0 end,25)
else print("GROWTH bytes KB") top(function(k) return math.floor((b.b[k]-(a.b[k] or 0))/1024) end,40) print("GROWTH count") top(function(k) return b.c[k]-(a.c[k] or 0) end,40) end
