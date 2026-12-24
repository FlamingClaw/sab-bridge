--id:1798114198586
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local H=game:GetService("HttpService") local SI=require(RS.Modules.SquishyInfo)
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM
local o={}
local function p(...) local t={...} for i=1,select("#",...) do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
local S=SAB.S
p("ACC",LP.Name,"os",os.time(),"clock",("%.1f"):format(os.clock()),"rolls",S.rolls,"bought",S.bought,"placed",S.placed,"sold",S.sold,"running",S.running,"holdpull",T.hu and T.hu.pulls,"dp",T.dp and T.dp.n,T.dp and T.dp.pulls,"teamver",T.VERSION or T.v or T.ver)
p("BEST",T.BEST,T.BESTNAME,T.BESTRAR,"mode",T.mode,"full",T.full,"glazeHere",T.glazeHere,"starter",T.starter,"paused",T.paused)
p("fill",T.fill.best,T.fill.cap,T.fill.entries,"Best",SAB.CFG.Best,"AutoIndex",SAB.CFG.AutoIndex,"NoWax",SAB.CFG.NoWax,"MainAcc",SAB.CFG.MainAccount,"Crates",SAB.CFG.Crates,"BestCrate",SAB.CFG.BestCrate)
local tg={} for k in pairs(SAB.CFG.Targets) do tg[#tg+1]=k end table.sort(tg) p("targets",table.concat(tg,","))
local w={} for k in pairs(type(SAB.CFG.WaxOk)=="table" and SAB.CFG.WaxOk or {}) do w[#w+1]=k end p("waxok",SAB.CFG.WaxOk==nil and "nil" or table.concat(w,","))
local n={} for k in pairs(SAB.IX.need or {}) do n[#n+1]=k end p("need",table.concat(n,","),"stackMin",SAB.IX.stackMin,"msg",SAB.IX.msg)
local a={} for k,v in pairs(LP:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end table.sort(a) p("ATTR",table.concat(a," ; "))
local ok,v=pcall(function() return RS.Remotes.EditStack:InvokeServer("State",nil) end)
local st=ok and v and v.state or {}
local by={} for _,e in ipairs(st.entries or {}) do local k=tostring(e.name).."|"..tostring(e.glaze or "")..(e.favorite and "|FAV" or "") by[k]=(by[k] or 0)+1 end
local l={} for k,c in pairs(by) do l[#l+1]=c.."x "..k end table.sort(l)
p("STACK",#(st.entries or {}),"cap",st.capacity,"inc",st.incomePerSecond,table.concat(l,", "))
local s2={} for i,e in ipairs(type(st.stored)=="table" and st.stored or {}) do local k=tostring(e.name).."|"..tostring(e.glaze or "")..(e.favorite and "|FAV" or "") s2[k]=(s2[k] or 0)+(tonumber(e.count) or 1) end
local l2={} for k,c in pairs(s2) do l2[#l2+1]=c.."x "..k end table.sort(l2) p("STORED",table.concat(l2,", "))
local e1=st.entries and st.entries[1] p("entry1",select(2,pcall(H.JSONEncode,H,e1))) local ks={} for k,x in pairs(st) do ks[#ks+1]=k..(type(x)~="table" and "="..tostring(x) or "") end p("statekeys",table.concat(ks,","))
local plot=S.plot local ws=plot and plot:FindFirstChild("WaxStations")
local wx={} for _,x in ipairs(ws and ws:GetChildren() or {}) do local nm="-" if x:GetAttribute("HasSquishy") then local ph=x:FindFirstChild("SquishyPlaceHolder") for _,c in ipairs(ph and ph:GetChildren() or {}) do if c:IsA("Model") then nm=c.Name end end end wx[nm]=(wx[nm] or 0)+1 end
local l3={} for k,c in pairs(wx) do l3[#l3+1]=c.."x "..k end p("WAX",table.concat(l3,", ")) 
local s1=ws and ws:GetChildren()[1] if s1 then p("st1attr",select(2,pcall(H.JSONEncode,H,s1:GetAttributes()))) end
p("pad",T.padName and T.padName(),"SIbest",SI[T.BESTNAME] and SI[T.BESTNAME].displayName, SI[T.BESTNAME] and SI[T.BESTNAME].income)
p("EVENTS",table.concat(SAB.evAll or {}," / "))
p("LOG",table.concat(SAB.logAll or {}," \n "))
p("TLOG",table.concat(T.log or {}," \n "))
B.post("butter1_"..LP.Name,table.concat(o,"\n"))
print(LP.Name,os.time(),"rolls",S.rolls,"evAll",SAB.evAll and #SAB.evAll)
