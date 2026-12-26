--id:1798324539891
--to:PINKYSAYSG
local O=getgenv().PTO local now=workspace:GetServerTimeNow() print(B.me,"events",#O.ev,"waxes",#O.ord,"min",(os.time()-O.t0)/60)
local C=PTC_FROM or 1
for i=math.max(C,1),#O.ev do local e=O.ev[i] print(("E %.1f %s %s"):format(e[1]-O.t0,e[2],e[3])) end
for _,q in ipairs(O.ord) do local e=O.w[q] if not e.old then local a={} for k,v in pairs(e.a) do a[#a+1]=k.."="..tostring(v) end table.sort(a) print(("W %.1f %s %s l0=%.0f L=%s h=%d th=%s lh=%s done=%s lastL=%.0f | %s"):format(e.t-O.t0,e.o,tostring(e.n),e.l0,tostring(e.L),e.h,e.th and ("%.0f"):format(e.th) or "-",e.lh and ("%.0f"):format(e.lh) or "-",e.done and ("%.0f"):format(e.done) or "run",e.lastL or 0,table.concat(a," "))) end end
