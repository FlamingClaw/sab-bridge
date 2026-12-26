--id:1798320131744
--to:o_oFlame3
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
print("ver",game.PlaceVersion,"place",game.PlaceId)
local list={}
for _,x in ipairs(RS.Modules:GetDescendants()) do if x:IsA("ModuleScript") then list[#list+1]=x end end
for _,x in ipairs(LP.PlayerScripts:GetDescendants()) do if (x:IsA("LocalScript") or x:IsA("ModuleScript")) then local f=x:GetFullName() if not f:find("PlayerModule") and not f:find("TopbarIcon") and not f:find("VirtualCursor") and not f:find("IntroCutscene") then list[#list+1]=x end end end
local r={} for _,x in ipairs(game:GetDescendants()) do if (x:IsA("RemoteEvent") or x:IsA("RemoteFunction") or x:IsA("UnreliableRemoteEvent")) and not x:GetFullName():find("RobloxReplicatedStorage") then r[#r+1]=x.ClassName.." "..x:GetFullName() end end table.sort(r) B.post("remotes",table.concat(r,"\n"))
local function dump(t,d,seen) if type(t)~="table" then return type(t)=="function" and "fn" or tostring(t) end seen=seen or {} if seen[t] or d>7 then return "{..}" end seen[t]=true local s={} for k,v in pairs(t) do s[#s+1]=tostring(k).."="..dump(v,d+1,seen) end seen[t]=nil table.sort(s) return "{"..table.concat(s,",").."}" end
local dd={} for _,x in ipairs(RS.Modules:GetChildren()) do if x:IsA("ModuleScript") then local ok,m=pcall(require,x) dd[#dd+1]="@@@DATA "..x.Name.."\n"..(ok and dump(m,0):sub(1,60000) or "ERR "..tostring(m)) end end
local buf,sz,part,dp=  {},0,0,0
for _,s in ipairs(dd) do buf[#buf+1]=s sz=sz+#s if sz>350000 then dp=dp+1 B.post("data"..dp,table.concat(buf,"\n")) buf,sz={},0 end end
if sz>0 then dp=dp+1 B.post("data"..dp,table.concat(buf,"\n")) end
buf,sz={},0 local fail,t0=0,os.clock()
local function flush() if sz>0 then part=part+1 B.post("src"..part,table.concat(buf,"\n")) buf,sz={},0 end end
for i,x in ipairs(list) do
  local ok,s=pcall(decompile,x) if not ok or type(s)~="string" then fail=fail+1 s="-- FAIL "..tostring(s) end
  local f=x:GetFullName():gsub("^Players%.[^.]+%.",""):gsub("^ReplicatedStorage%.","")
  buf[#buf+1]="@@@FILE "..f.."\n"..s sz=sz+#s
  if sz>350000 then flush() end
  task.wait(0.05)
end
flush()
print("dumped",#list,"parts",part,"dataparts",dp,"fail",fail,"sec",math.floor(os.clock()-t0))
