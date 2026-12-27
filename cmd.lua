--id:1798407319159
--to:o_oFlame3,FlamedYou2
local G=getgenv() local T,LP,S=G.SAB_TEAM,game.Players.LocalPlayer,G.SAB local RS=game.ReplicatedStorage
print("=== "..B.me,os.date("%H:%M:%S"),"os.clock",math.floor(os.clock()))
local function ser(x,dep) if type(x)~="table" then return tostring(x) end if dep<=0 then return "{..}" end local o={} local c=0 for k,v in pairs(x) do c=c+1 if c<=40 then o[#o+1]=tostring(k).."="..ser(v,dep-1) end end table.sort(o) return "{"..table.concat(o,",").."}" end
local function st(n,dep,cut) local r=RS.Remotes:FindFirstChild(n) local res=table.pack(pcall(function() return r:InvokeServer("state") end)) local o={} for i=2,res.n do o[#o+1]=ser(res[i],dep) end print("STATE "..n,table.concat(o," / "):sub(1,cut)) task.wait(1.2) end
st("ChristmasPassAction",3,1500) st("AdventAction",3,900) st("WrappingAction",3,700) st("DiceAction",2,700) st("ElfJobsAction",4,900) st("ChristmasAction",2,900)
print("LOGN",#T.log) local n=0 for i=1,#T.log do local l=tostring(T.log[i]) n=n+#l if n<5200 then print("L",l:sub(1,190)) end end
