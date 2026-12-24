--id:1798117909398
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local H=game:GetService("HttpService") local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local S=SAB.S
local C=getgenv().CORE_S local out={me=LP.Name,t=os.time(),done=C.done,dur=C.dur,fr=C.fr,up=C.up,dn=C.dn,pad=C.pad,ev=C.ev,busy=C.busy,t0=C.t0,clk=os.clock()}
out.gc=LP:GetAttribute("GlazeCharges") out.gp=LP:GetAttribute("GoldenPulls") out.range=LP:GetAttribute("LuckRange") out.ips=LP:GetAttribute("IncomePerSecond")
out.fw={} for _,x in ipairs(S.plot.WaxStations:GetChildren()) do for _,d in ipairs(x:GetDescendants()) do if d:IsA("ProximityPrompt") and d.Name=="FinishWaxPrompt" then local k=d.ActionText..(d.Enabled and "" or "(off)") out.fw[k]=(out.fw[k] or 0)+1 end end end
out.log={} for i,s in ipairs(SAB.logAll) do out.log[i]=s end
local st=getgenv().CORE_W if not st then st={t0=os.clock(),wall=os.time(),g={},fin={},gp={},r={},cn={}} getgenv().CORE_W=st
 local function w(a,l) st.cn[#st.cn+1]=LP:GetAttributeChangedSignal(a):Connect(function() l[#l+1]={math.floor(os.clock()-st.t0),LP:GetAttribute(a)} end) end
 w("GlazeCharges",st.g) w("GoldenPulls",st.gp) w("LuckRange",st.r)
 for _,x in ipairs(S.plot.WaxStations:GetChildren()) do st.cn[#st.cn+1]=x:GetAttributeChangedSignal("HasSquishy"):Connect(function() st.fin[#st.fin+1]={math.floor(os.clock()-st.t0),tonumber(x.Name),x:GetAttribute("HasSquishy") and 1 or 0,LP:GetAttribute("GlazeCharges"),SAB.TM.cur} end) end
 st.cn[#st.cn+1]=S.plot.SquishyStack.ChildAdded:Connect(function(m) task.delay(1,function() st.fin[#st.fin+1]={math.floor(os.clock()-st.t0),m.Name,m:GetAttribute("Glaze") or "",LP:GetAttribute("GlazeCharges")} end) end)
 task.delay(5400,function() for _,c in ipairs(st.cn) do pcall(function() c:Disconnect() end) end end) end
print(H:JSONEncode(out))
