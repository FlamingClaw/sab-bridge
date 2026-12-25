--id:1798203428047
--to:Lightning_God121
local o=getgenv().DOBS local rows={} for i=math.max(1,#o.rows-12),#o.rows do rows[#rows+1]=o.rows[i] end
local S=getgenv().SAB.S
local out={}
for _,p in ipairs(S.plot.Parent:GetChildren()) do local ws=p:FindFirstChild("WaxStations") local b,n,f=0,0,0 for _,st in ipairs(ws and ws:GetChildren() or {}) do n=n+1 if st:GetAttribute("HasSquishy") then b=b+1 if st:GetAttribute("PourFull") then f=f+1 end end end out[#out+1]=p.Name..":"..b.."/"..n.." full "..f end
local d={} for k,v in pairs(getgenv().DPAD and getgenv().DPAD.n or {}) do local t=0 for _,c in pairs(v) do t=t+c end d[#d+1]=k.."="..t end
print(B.me,os.time(),"\n"..table.concat(rows,"\n").."\n"..table.concat(out," | ").."\npads since "..tostring(getgenv().DPAD and getgenv().DPAD.t0).." "..table.concat(d," "))
