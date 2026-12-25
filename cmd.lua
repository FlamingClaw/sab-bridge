--id:1798203197880
--to:Lightning_God121
-- log pad rolls of all six bases for the rest of the session (read-only)
local G=getgenv() local S=G.SAB.S
G.DPAD=G.DPAD or {} local D=G.DPAD
if D.conns then for _,c in ipairs(D.conns) do pcall(function() c:Disconnect() end) end end
D.conns={} D.n=D.n or {} D.t0=D.t0 or os.time()
local seen=""
for _,p in ipairs(S.plot.Parent:GetChildren()) do
 local r=p:FindFirstChild("RolledSquishy") or p:FindFirstChild("RolledSquishy",true)
 if r then seen=seen..p.Name..":"..r.ClassName.." "
  D.n[p.Name]=D.n[p.Name] or {}
  D.conns[#D.conns+1]=r.ChildAdded:Connect(function(c) local t=D.n[p.Name] t[c.Name]=(t[c.Name] or 0)+1 end)
 end
end
print(B.me,seen)
-- the EditStack State: capacity, inventory
local ok,st=pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State") end)
local k={} if type(st)=="table" then for a,b in pairs(st) do k[#k+1]=a.."="..(type(b)=="table" and ("#"..#b) or tostring(b)) end end
print(table.concat(k," "))
if type(st)=="table" then local h={} for _,e in ipairs(st.entries or {}) do h[e.name]=(h[e.name] or 0)+1 end local z={} for a,b in pairs(h) do z[#z+1]=a.."="..b end print("stack",table.concat(z," "))
 z={} local tot=0 for _,e in ipairs(st.stored or {}) do tot=tot+(e.count or 1) z[#z+1]=e.name.."/"..tostring(e.glaze).."="..tostring(e.count) end print("inventory",tot,table.concat(z," "):sub(1,1800)) end
