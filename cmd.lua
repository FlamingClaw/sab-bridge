--id:1798323699675
--to:o_oFlame3,PINKYSAYSG
local G=getgenv() local T=G.SAB_TEAM local LP=game:GetService("Players").LocalPlayer
local q={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("glaz") or l:find("charge") or l:find("boost") or l:find("roll") or l:find("luck") or l:find("best") or l:find("cash") or l:find("money") then q[#q+1]=k.."="..tostring(v):sub(1,80) end end table.sort(q) print("==",LP.Name,table.concat(q," | "))
print("wrapmsg",T.wrap.msg,"inWorkshop",LP:GetAttribute("InWorkshop"),"notestats",T.stats and "y")
local ok,files=pcall(listfiles,"SAB") if ok then local n={} for _,f in ipairs(files) do n[#n+1]=f:match("[^/\\]+$") end print("files",table.concat(n," "):sub(1,1500)) end
