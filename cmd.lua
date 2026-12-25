--id:1798206339650
--to:all
local G=getgenv() local T=G.SAB_TEAM print(B.me,"team",tostring(T and (T.VERSION or T.ver or T.V)),"dt",os.date("%H:%M"))
if G.MEMT2 then local t=G.MEMT2 print("  fix",t.pf.off,"scopes",t.pf.scopes,"troves",t.pf.troves,"ms",t.pf.ms,"err",tostring(t.err),"stop",tostring(t.stop)) end
