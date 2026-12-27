--id:1798413253013
--to:trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM local U=S.U
print("CHURN",tostring(S.VERSION or getgenv().SAB_VERSION),"team",T.version,"run",tostring(S.S.running),"uiErrs",tostring(S.S.uiErrs),"mem",S.PF.mem,"real",tostring(S.PF.memReal),"locks",tostring(U.locks and next(U.locks)~=nil))
for _,l in ipairs(S.S.logAll or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:find("ERR") or l:find("attempt") then print("  ",l:sub(1,250)) end end
for _,l in ipairs(T.log) do l=tostring(l) if l:lower():find("error") or l:find("attempt") then print("  T ",l:sub(1,250)) end end
