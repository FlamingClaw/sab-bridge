--id:1798114285529
--to:all
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local H=game:GetService("HttpService") local T=getgenv().SAB_TEAM local R=RS.Remotes
local function dump(t,d) if type(t)~="table" then return tostring(t) end if d>6 then return ".." end local s={} for k,v in pairs(t) do s[#s+1]=tostring(k).."="..dump(v,d+1) end table.sort(s) return "{"..table.concat(s,",").."}" end
local o={}
local function P(...) local s={} for i=1,select("#",...) do s[i]=tostring((select(i,...))) end o[#o+1]=table.concat(s," ") end
P("clock utc",os.date("!%m-%d %H:%M"),"local",os.date("%m-%d %H:%M"),"server",math.floor(workspace:GetServerTimeNow()),"placev",game.PlaceVersion)
local a={} for k,v in pairs(LP:GetAttributes()) do a[#a+1]=k.."="..tostring(v):sub(1,160) end table.sort(a) P("ATTR",table.concat(a," | "))
local b={} for k,v in pairs(RS:GetAttributes()) do b[#b+1]=k.."="..tostring(v):sub(1,80) end table.sort(b) P("RSATTR",table.concat(b," | "))
for _,n in ipairs({"AdventAction","ChristmasAction","ChristmasPassAction","WrappingAction","DiceAction","ElfJobsAction"}) do
  local r=R:FindFirstChild(n)
  if r then local res=table.pack(pcall(function() return r:InvokeServer("state") end)) local s={} for i=1,res.n do s[i]=dump(res[i],0) end P("STATE",n,table.concat(s," ; ")) end
  task.wait(0.4)
end
if T then
 P("T best",tostring(T.BEST),"v",tostring(T.version),"adv",tostring(T.adv and T.adv.msg),"elf",tostring(T.elf and T.elf.msg),"cur",dump(T.elf and T.elf.cur,3),"wrap",tostring(T.wrap and T.wrap.msg),"done",tostring(T.wrap and T.wrap.done),"snow",tostring(T.snow and T.snow.msg),"lim",tostring(T.lim and T.lim.msg))
 for _,l in ipairs(T.log or {}) do local s=tostring(l) if s:find("ADVENT") or s:find("ELF") or s:find("WRAP") or s:find("SNOW") or s:find("pass") or s:find("LIMITED") then P("  L",s:sub(1,200)) end end
end
B.post("xmas",table.concat(o,"\n")) print(B.me,"ok",#o)
