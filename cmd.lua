--id:1798324513075
--to:all
local O=getgenv().PTP local S=getgenv().SAB local T=getgenv().SAB_TEAM local m=(os.time()-O.t0)/60 local a={} for k,v in pairs(O.by) do a[#a+1]=k.."="..v end table.sort(a) local b={} for k,v in pairs(O.tm) do b[#b+1]=k..("=%.1f%%"):format(v/O.k*100) end
print(B.me,("%.1f min pads %d (%.1f/min) pulls %d |"):format(m,O.n,O.n/m,T.dp.pulls-O.pulls0),table.concat(a," "),"| teams",table.concat(b," "))
