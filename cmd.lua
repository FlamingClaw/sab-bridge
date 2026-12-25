--id:1798203682211
--to:Lightning_God121
local o=getgenv().DOBS local rows={} for i=math.max(1,#o.rows-9),#o.rows do rows[#rows+1]=o.rows[i] end
local S=getgenv().SAB.S local X=getgenv().DEXP
local out={}
for _,p in ipairs(S.plot.Parent:GetChildren()) do local ws=p:FindFirstChild("WaxStations") local b,n,f,e=0,0,0,{} for _,st in ipairs(ws and ws:GetChildren() or {}) do n=n+1 if st:GetAttribute("HasSquishy") then b=b+1 if st:GetAttribute("PourFull") then f=f+1 end e[#e+1]=math.floor(((st:GetAttribute("PourEnd") or 0)-os.time())/60) end end table.sort(e) out[#out+1]=p.Name..":"..b.."/"..n.." full "..f.." min "..table.concat(e,",") end
local L={} for i=math.max(1,#X.log-22),#X.log do L[#L+1]=X.log[i] end
print(B.me,os.time(),"\n"..table.concat(rows,"\n").."\n"..table.concat(out,"\n").."\n"..table.concat(L,"\n").."\nnow "..X.inv().." mode "..tostring(getgenv().SAB_TEAM.mode).." seats "..tostring(workspace:FindFirstChild("NightSeats")))
