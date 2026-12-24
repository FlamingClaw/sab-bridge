--id:1798152014834
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer local H=game:GetService("HttpService") local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local S=SAB.S
for _,n in ipairs({"CORE_S","CORE_W"}) do local c=getgenv()[n] for _,x in ipairs(c and c.cn or {}) do pcall(function() x:Disconnect() end) end getgenv()[n]=nil end
local o={me=LP.Name,t=os.time(),clk=os.clock(),lead=SAB.CFG.GlazeLead,range=LP:GetAttribute("LuckRange"),gp=LP:GetAttribute("GoldenPulls"),gc=LP:GetAttribute("GlazeCharges"),ips=LP:GetAttribute("IncomePerSecond"),flakes=LP:GetAttribute("Snowflakes"),placed=S.placed,bought=S.bought,gifts=T.gifts,mode=T.mode,dp=T.dp.pulls,ds=LP:GetAttribute("PetSocialWax"),fast=LP:GetAttribute("WrapFastWaxEnds"),gpw=LP:GetAttribute("GuildPerkWax"),srv=workspace:GetServerTimeNow(),fin=SAB.TM.finished,gl=SAB.TM.glazed,sold=S.sold,hu=T.hu and {T.hu.passed,T.hu.bought,T.hu.pulls}}
o.w={} o.free=0 o.left={} local fw={} for _,x in ipairs(S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then local n="?" for _,c in ipairs(x.SquishyPlaceHolder:GetChildren()) do if c:IsA("Model") then n=c.Name:gsub("Butter","") end end o.w[n]=(o.w[n] or 0)+1 o.left[#o.left+1]=math.floor((SAB.TM.left(x) or -60)/60) else o.free=o.free+1 end
 for _,d in ipairs(x:GetDescendants()) do if d:IsA("ProximityPrompt") and d.Name=="FinishWaxPrompt" and d.Enabled then fw[d.ActionText]=(fw[d.ActionText] or 0)+1 end end end o.fw=fw table.sort(o.left)
local ok2,v=pcall(function() return RS.Remotes.EditStack:InvokeServer("State",nil) end) local st=ok2 and v and v.state or {}
o.stk={} for _,e in ipairs(st.entries or {}) do local k=e.name:gsub("Butter","").."|"..(e.glaze or "") o.stk[k]=(o.stk[k] or 0)+1 end
o.sto={} for _,e in ipairs(type(st.stored)=="table" and st.stored or {}) do local k=e.name:gsub("Butter","").."|"..(e.glaze or "")..(e.unwaxed and "|RAW" or "") if (e.glaze or "")~="" and (k:find("Frosted") or k:find("Dino") or k:find("Mooncake")) or k:find("Frosted") then o.sto[k]=(o.sto[k] or 0)+(tonumber(e.count) or 1) end end
o.log=SAB.logAll o.tlog=T.log
local C={t0=os.clock(),pad={},ev={},st={},cn={},fin={},pb={}} getgenv().CORE_S=C local function t() return math.floor((os.clock()-C.t0)*100)/100 end
C.cn[1]=S.plot.RolledSquishy.ChildAdded:Connect(function(m) C.pad[#C.pad+1]={t(),(m.Name:gsub("Butter",""))} end)
for _,a in ipairs({"SquishyEquipped","AutoRollPaused","GoldenPulls","GlazeCharges"}) do C.cn[#C.cn+1]=LP:GetAttributeChangedSignal(a):Connect(function() C.ev[#C.ev+1]={t(),a,tostring(LP:GetAttribute(a))} end) end
C.cn[#C.cn+1]=LP:GetAttributeChangedSignal("PetRollSpeed"):Connect(function() C.pb[#C.pb+1]={t(),LP:GetAttribute("PetRollSpeed"),SAB.TM.want} end)
for _,x in ipairs(S.plot.WaxStations:GetChildren()) do C.cn[#C.cn+1]=x:GetAttributeChangedSignal("HasSquishy"):Connect(function() C.fin[#C.fin+1]={t(),tonumber(x.Name),x:GetAttribute("HasSquishy") and 1 or 0} end) end
C.cn[#C.cn+1]=game:GetService("RunService").Heartbeat:Connect(function(dt) local b=(S.running and "" or "HELD ")..((S.busyText~="" and S.busyText) or "-") C.st[b]=(C.st[b] or 0)+dt end)
task.delay(720,function() C.dur=os.clock()-C.t0 for _,c in ipairs(C.cn) do pcall(function() c:Disconnect() end) end end)
print(H:JSONEncode(o))
