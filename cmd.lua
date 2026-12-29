--id:1798526557589
--to:o_oFlame3
local T=getgenv().SAB_TEAM print(B.me,"v"..T.version,"pid",T.myPid(),"closer",tostring(T.closerOn()))
if T.role=="main" then for _,f in ipairs(listfiles("SAB/closer")) do print("  ",f) end for _,n in ipairs({"helper","look","log"}) do local ok,b=pcall(readfile,"SAB/closer/"..n..".txt") if ok then print(n..":\n"..tostring(b):sub(-1800)) end end end
