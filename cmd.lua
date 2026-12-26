--id:1798323462676
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local G=getgenv() local T=G.SAB_TEAM local LP=game:GetService("Players").LocalPlayer
print("==",LP.Name,"v",T.version,"log#",#T.log)
local n=0 for i=#T.log,1,-1 do local l=T.log[i] if type(l)=="table" then l=l.t or l.text or l.msg or l[2] or l[1] end l=tostring(l) if l:find("WRAP") or l:find("SNOWFL") or l:find("PRESENT") then n=n+1 print("LOG",l:sub(1,220)) if n>9 then break end end end
print("sample",tostring(T.log[#T.log]):sub(1,150))
for _,f in ipairs((listfiles and pcall(listfiles,"SAB") and listfiles("SAB")) or {}) do if f:lower():find("log") and f:find(LP.Name) then print("F",f) end end
local SAB=G.SAB print("churn log#",#(SAB.logAll or {})) local k=0 for i=#(SAB.logAll or {}),1,-1 do local l=SAB.logAll[i] l=type(l)=="table" and (l.t or "") or tostring(l) if l:lower():find("inventor") or l:lower():find("storage") or l:lower():find("sold") then k=k+1 print("CH",l:sub(1,200)) if k>5 then break end end end
