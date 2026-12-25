--id:1798203314439
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end local S=G.REGS local a,b=S[1],S[#S]
for i,r in ipairs(S) do local ty={} for k,v in pairs(r.ty) do ty[#ty+1]=k.."="..v end print(i,"heapMB",math.floor(r.heap/1024),"len",r.len,"took",r.done-r.t,table.concat(ty," ")) end
for _,w in ipairs({"th","fn","tb"}) do local l={} for k,v in pairs(b[w]) do local g=#S>1 and v-(a[w][k] or 0) or v l[#l+1]={g,k,v} end table.sort(l,function(x,y) return x[1]>y[1] end) print("== "..w) for i=1,math.min(28,#l) do print("  ",l[i][1],"of",l[i][3],l[i][2]:sub(1,170)) end end
