--id:1798118135863
--to:o_oFlame3,FlamedYou2
local LP=game.Players.LocalPlayer local SAB=getgenv().SAB local S=SAB.S local C=getgenv().CORE_S
for _,c in ipairs(C and C.cn or {}) do pcall(function() c:Disconnect() end) end
C={t0=os.clock(),wall=os.time(),pad={},ev={},rs={},cn={},ar={}} getgenv().CORE_S=C local function t() return math.floor((os.clock()-C.t0)*100)/100 end
C.cn[1]=S.plot.RolledSquishy.ChildAdded:Connect(function(m) C.pad[#C.pad+1]={t(),(m.Name:gsub("Butter",""))} end)
for _,a in ipairs({"SquishyEquipped","AutoRollPaused","AutoRollOn","GoldenPulls","LuckRange","WaxingCount"}) do C.cn[#C.cn+1]=LP:GetAttributeChangedSignal(a):Connect(function() C.ev[#C.ev+1]={t(),a,tostring(LP:GetAttribute(a))} end) end
C.st={} local last C.cn[#C.cn+1]=game:GetService("RunService").Heartbeat:Connect(function(dt) local b=(S.running and "" or "HELD ")..((S.busyText~="" and S.busyText) or "-") C.st[b]=(C.st[b] or 0)+dt
 local r=S.reason if r~=last and #C.rs<700 and (tostring(r):find("hold") or tostring(r):find("wax") or tostring(r):find("buy") or tostring(r):find("confirm") or tostring(last):find("hold")) then C.rs[#C.rs+1]={t(),tostring(r):sub(1,70)} end last=r end)
task.delay(1800,function() C.dur=os.clock()-C.t0 for _,c in ipairs(C.cn) do pcall(function() c:Disconnect() end) end end)
print(LP.Name,os.time(),LP:GetAttribute("AutoRollPaused"),LP:GetAttribute("LuckRange"),LP:GetAttribute("GoldenPulls"),S.placed,S.bought)
