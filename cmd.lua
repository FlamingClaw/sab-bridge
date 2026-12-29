--id:1798521890892
--to:FlamedYou2
local names={} for _,t in ipairs({getgenv(),getrenv and getrenv() or {}}) do for k in pairs(t) do if type(k)=="string" then names[k]=true end end end
if getreg then end
local L={} for k in pairs(names) do local l=k:lower() if l:find("exit") or l:find("kill") or l:find("close") or l:find("quit") or l:find("proc") or l:find("pid") or l:find("shut") or l:find("launch") or l:find("window") or l:find("client") or l:find("key") or l:find("account") or l:find("real") or l:find("messagebox") or l:find("exec") then L[#L+1]=k.."("..type(getgenv()[k])..")" end end table.sort(L) print(#L,table.concat(L," "))
print(identifyexecutor and table.concat({identifyexecutor()}," "))
for _,n in ipairs({"real","Real","syn","fluxus","crypt","debug","cache","WebSocket"}) do local t=getgenv()[n] if type(t)=="table" then local o={} for k in pairs(t) do o[#o+1]=tostring(k) end print(n,table.concat(o," "):sub(1,600)) end end
local n=0 for _ in pairs(getgenv()) do n=n+1 end print("genv",n)
