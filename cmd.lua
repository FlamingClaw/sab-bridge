--id:1798117131158
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local H=game:GetService("HttpService") local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local S=SAB.S
local o={} local function p(...) local t={...} for i=1,select("#",...) do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
p("ACC",LP.Name,os.time(),("%.1f"):format(os.clock()),"srv",("%.0f"):format(workspace:GetServerTimeNow()),"placed",S.placed,"bought",S.bought,"gifts",T.gifts,"dp",T.dp.pulls,"mode",T.mode)
local a={} for k,v in pairs(LP:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end table.sort(a) p("ATTR",table.concat(a," ; "))
local plot=S.plot local lv=plot.Lever p("LEVER",H:JSONEncode(lv:GetAttributes()))
local w=lv:FindFirstChild("Wheel") local pr=w and w:FindFirstChildWhichIsA("ProximityPrompt") if pr then p("PROMPT",pr.Enabled,pr.HoldDuration,pr.MaxActivationDistance,pr.ActionText,H:JSONEncode(pr:GetAttributes())) end
local ok,v=pcall(function() return RS.Remotes.EditStack:InvokeServer("State",nil) end) local st=ok and v and v.state or {}
local by={} for _,e in ipairs(st.entries or {}) do local k=tostring(e.name):gsub("Butter","").."|"..tostring(e.glaze or "")..(e.favorite and "|FAV" or "") by[k]=(by[k] or 0)+1 end
local l={} for k,c in pairs(by) do l[#l+1]=c.."x"..k end table.sort(l) p("STACK",#(st.entries or {}),st.capacity,st.incomePerSecond,table.concat(l,", "))
local s2={} for _,e in ipairs(type(st.stored)=="table" and st.stored or {}) do local k=tostring(e.name):gsub("Butter","").."|"..tostring(e.glaze or "")..(e.unwaxed and "|RAW" or "") s2[k]=(s2[k] or 0)+(tonumber(e.count) or 1) end
local l2={} for k,c in pairs(s2) do l2[#l2+1]=c.."x"..k end table.sort(l2) p("STORED",table.concat(l2,", ")) 
local ks={} for k,x in pairs(st) do ks[#ks+1]=k..(type(x)~="table" and "="..tostring(x) or "") end p("KEYS",table.concat(ks,","))
local now=workspace:GetServerTimeNow() local wx={}
for _,x in ipairs(plot.WaxStations:GetChildren()) do local at=x:GetAttributes() if at.HasSquishy then local nm="?" local ph=x:FindFirstChild("SquishyPlaceHolder") for _,c in ipairs(ph and ph:GetChildren() or {}) do if c:IsA("Model") then nm=c.Name:gsub("Butter","") end end
 wx[#wx+1]=x.Name..":"..nm..":left"..math.floor((SAB.TM.left(x) or -1)/60).."/end"..math.floor(((at.PourEnd or 0)-now)/60).."/h"..select(2,tostring(at.Helpers or ""):gsub("%d+",""))..(at.PourFull and "F" or "") else wx[#wx+1]=x.Name..":FREE" end end p("WAX",table.concat(wx," "))
local s1=plot.WaxStations:FindFirstChild("1") p("ST1",H:JSONEncode(s1:GetAttributes()))
local pp={} for _,d in ipairs(s1:GetDescendants()) do if d:IsA("ProximityPrompt") then pp[#pp+1]=d.Name.."/"..d.ActionText.."/"..d.ObjectText.."/"..tostring(d.Enabled).."/"..d.HoldDuration.."/"..d.Parent.Name end end p("STP",table.concat(pp," ; "))
local d=SAB.PX.data() or {} local nm={} local bo={} for _,q in ipairs(d.pets or {}) do nm[tostring(q.id)]=(q.variant or "").." "..q.name end
local function names(x) local c={} for _,i in ipairs(x or {}) do local n=nm[tostring(i)] or "?" c[n]=(c[n] or 0)+1 end local r={} for n,k in pairs(c) do r[#r+1]=k.."x"..n end return table.concat(r,"+") end
for _,t in ipairs(d.teams or {}) do local sp=SAB.TM.speedOf(t.name) p("TEAM",t.name,names(t.pets),sp and ("%.3f/%.3f"):format(sp[1],sp[2])) end p("WORN",names(d.equipped),SAB.TM.cur,"cfg",SAB.CFG.TeamNormal,SAB.CFG.TeamWax,SAB.CFG.TeamGlaze,SAB.CFG.TeamFull,"done",SAB.TM.finished,SAB.TM.glazed,"sw",SAB.TM.switches)
p("CFG","Help",SAB.CFG.Help,"Every",SAB.CFG.Every,"collectLeft",SAB.QX.collectLeft,"Targets",(function() local t={} for k in pairs(SAB.CFG.Targets) do t[#t+1]=k end return table.concat(t,",") end)())
p("NEED",(function() local t={} for k in pairs(SAB.IX.need or {}) do t[#t+1]=k end return table.concat(t,",") end)())
local g=LP.PlayerGui:FindFirstChild("MainGui") p("ANNO",H:JSONEncode(RS:GetAttributes()):sub(1,1500))
-- passive timing sampler, 12 min
local C={t0=os.clock(),up={},dn={},ev={},pad={},cn={}} getgenv().CORE_S=C
if pr then C.cn[1]=pr:GetPropertyChangedSignal("Enabled"):Connect(function() local q=pr.Enabled and C.up or C.dn q[#q+1]=os.clock()-C.t0 end) end
C.cn[2]=plot.RolledSquishy.ChildAdded:Connect(function(m) C.pad[#C.pad+1]={os.clock()-C.t0,m.Name,m:GetAttribute("GoldenRoll") and 1 or 0} end)
for _,x in ipairs(plot.WaxStations:GetChildren()) do C.cn[#C.cn+1]=x:GetAttributeChangedSignal("HasSquishy"):Connect(function() C.ev[#C.ev+1]={os.clock()-C.t0,x.Name,x:GetAttribute("HasSquishy") and 1 or 0} end) end
C.cn[#C.cn+1]=LP:GetAttributeChangedSignal("SquishyEquipped"):Connect(function() C.ev[#C.ev+1]={os.clock()-C.t0,"hand",tostring(LP:GetAttribute("SquishyEquipped"))} end)
C.busy={} C.cn[#C.cn+1]=game:GetService("RunService").Heartbeat:Connect(function(dt) C.fr=(C.fr or 0)+1 local b=S.busyText if b==nil or b=="" then b="-" end C.busy[b]=(C.busy[b] or 0)+dt end)
task.delay(720,function() C.dur=os.clock()-C.t0 for _,c in ipairs(C.cn) do pcall(function() c:Disconnect() end) end C.done=true end)
print(table.concat(o,"\n"))
