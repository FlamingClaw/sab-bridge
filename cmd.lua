--id:1798202825805
--to:Lightning_God121
local RS=game:GetService("ReplicatedStorage")
local function dump(t,d,seen) if type(t)~="table" then return tostring(t) end if seen[t] or d>6 then return "{..}" end seen[t]=true local s={} for k,v in pairs(t) do s[#s+1]=tostring(k).."="..(type(v)=="function" and "fn" or dump(v,d+1,seen)) end table.sort(s) seen[t]=nil return "{"..table.concat(s,",").."}" end
local o={} for _,m in ipairs(RS.Modules:GetChildren()) do if m:IsA("ModuleScript") then local ok,c=pcall(require,m) o[#o+1]="@@@DATA "..m.Name.."\n"..(ok and dump(c,0,{}) or "ERR "..tostring(c)):sub(1,60000) end task.wait() end
B.post("data",table.concat(o,"\n"))
local r={} for _,x in ipairs(RS:GetDescendants()) do if x:IsA("RemoteEvent") or x:IsA("RemoteFunction") or x:IsA("UnreliableRemoteEvent") then r[#r+1]=x.ClassName.." "..x:GetFullName() end end table.sort(r) B.post("remotes",table.concat(r,"\n"))
print("ok",#o)
