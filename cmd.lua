--id:1798204233980
--to:Lightning_God121
local o=getgenv().DOBS local rows={} for i=math.max(1,#o.rows-7),#o.rows do rows[#rows+1]=o.rows[i] end
local X=getgenv().DWX local T=getgenv().SAB_TEAM
local S=getgenv().SAB.S local out={}
for _,p in ipairs(S.plot.Parent:GetChildren()) do local ws=p:FindFirstChild("WaxStations") local b,n=0,0 for _,st in ipairs(ws and ws:GetChildren() or {}) do n=n+1 if st:GetAttribute("HasSquishy") then b=b+1 end end out[#out+1]=p.Name..":"..b.."/"..n end
print(B.me,os.time(),"\n"..table.concat(rows,"\n").."\n"..table.concat(out," ").."\n"..table.concat(X.log,"\n").."\nnotes "..table.concat(X.notes," ; ").."\nnow "..X.inv().." | "..T.dw.msg.." fails "..T.dw.fails)
