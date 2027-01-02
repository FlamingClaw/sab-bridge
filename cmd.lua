--id:1798925998222
--to:trashgame6o9
local RS=game:GetService("ReplicatedStorage")
local function dump(t,d,seen) d=d or 0 seen=seen or {} if type(t)~="table" then return tostring(t) end if seen[t] or d>7 then return "{..}" end seen[t]=true local s={} for k,v in pairs(t) do s[#s+1]=tostring(k).."="..(type(v)=="function" and "fn" or dump(v,d+1,seen)) end seen[t]=nil table.sort(s) return "{"..table.concat(s,",").."}" end
local o={}
for _,m in ipairs(RS.Modules:GetChildren()) do if m:IsA("ModuleScript") then local ok,c=pcall(require,m) o[#o+1]="@@@FILE "..m.Name.."\n"..(ok and dump(c) or "ERR "..tostring(c)) end end
B.post("data",table.concat(o,"\n"))
local r={} for _,x in ipairs(game:GetDescendants()) do if x:IsA("RemoteEvent") or x:IsA("RemoteFunction") or x:IsA("UnreliableRemoteEvent") then local f=x:GetFullName() if f:find("^ReplicatedStorage") then r[#r+1]=x.ClassName.." "..f end end end table.sort(r)
B.post("remotes",table.concat(r,"\n")) print("ok",#o,#r)
