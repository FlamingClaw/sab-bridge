--id:1798204386835
--to:o_oFlame3
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local e=0 for _,l in ipairs(T.log) do if l:lower():find("error") then e=e+1 print("  ",l:sub(1,200)) end end
local ok,v=pcall(T.teamView) print(B.me,"errors",e,"rows",ok and #v.rows or tostring(v),"problems",table.concat(T.hl and T.hl.own or {}," ; "),"tierSoon",tostring(T.tierSoon()),"tierNew",tostring(T.tierNew),"rank",T.tierRank,"BEST",T.BEST)
