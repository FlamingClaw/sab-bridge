--id:1798114411471
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local CFG,S=SAB.CFG,SAB.S local LP=game.Players.LocalPlayer
local RS=game.ReplicatedStorage local R=RS.Remotes
local o={} local function p(...) local t={...} for i=1,#t do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
local function dump(v,d) if type(v)~="table" then return tostring(v) end if d<=0 then return "{..}" end local t={} local n=0 for k,x in pairs(v) do n=n+1 if n>40 then t[#t+1]="..." break end t[#t+1]=tostring(k).."="..dump(x,d-1) end table.sort(t) return "{"..table.concat(t,",").."}" end
local function inv(n,...) local a=table.pack(...) local res,done task.spawn(function() res=table.pack(pcall(function() return R[n]:InvokeServer(table.unpack(a,1,a.n)) end)) done=true end) local t0=os.clock() while not done and os.clock()-t0<8 do task.wait(0.1) end return done and res or {false,"timeout"} end
p("now",os.date("%H:%M:%S"),"advmsg",T.adv.msg,"advat",math.floor(T.adv.at-os.clock()),"elf",T.elf.msg,"cur",T.elf.cur and T.elf.cur.id,"snow",T.snow.msg,"wrap",T.wrap.msg)
local a=inv("AdventAction","state") p("ADV",a[1],dump(a[2],3):sub(1,900))
task.wait(1.2)
local e=inv("ElfJobsAction","state") p("ELF",e[1],dump(e[2],2):sub(1,300),dump(e[3],4):sub(1,1500))
task.wait(1.2)
local w=inv("WrappingAction","state") p("WRAP",w[1],dump(w[2],4):sub(1,1500))
task.wait(1)
local es=inv("EditStack","State",nil) local st=type(es[2])=="table" and es[2].state
if st then local c={} for _,x in ipairs(st.entries or {}) do local k=tostring(x.name)..(x.glaze and ("*"..tostring(x.glaze)) or "") c[k]=(c[k] or 0)+1 end p("STACK cap",st.capacity,dump(c,1)) p("STORED",dump(st.stored,3):sub(1,900)) p("STKEYS",dump(st,1):sub(1,500)) end
task.wait(1)
local x=inv("ChristmasAction","state") p("XMAS",x[1],dump(x[2],3):sub(1,600),dump(x[3],3):sub(1,600))
p("fill",T.fill and T.fill.best,T.fill and T.fill.at,"full",T.full,"glazeHere",T.glazeHere,"hidPA",S.hidPurchaseApp and S.hidPurchaseApp:GetFullName(),S.hidPurchaseApp and S.hidPurchaseApp.Enabled)
p("inClan",T.clan.inClan,T.clan.name,"invites",#(T.clan.invites or {}),"asks",dump(T.clan.asks,3):sub(1,500))
local MPS=game:GetService("MarketplaceService") for _,ev in ipairs({"PromptProductPurchaseRequested","PromptGamePassPurchaseRequested","PromptPurchaseRequested","PromptBundlePurchaseRequested","PromptPremiumPurchaseRequested","PromptBulkPurchaseRequested","PromptSubscriptionPurchaseRequested","PromptCollectiblesPurchaseRequested","PromptRobloxPurchaseRequested","PromptCancelSubscriptionRequested","PromptPurchaseRequestedV2"}) do local ok,c=pcall(function() return #getconnections(MPS[ev]) end) p("ev",ev,ok,ok and c or tostring(c):sub(1,70)) end
p("rg",T.rg.n,"tr",T.tr.fails and dump(T.tr.fails,1),"skip",T.tr.skip and dump(T.tr.skip,1),"gh",T.gh.released,"pops",dump(T.pops,1),"gift",dump(T.gift,1),"calls",dump(T.calls,1),"asksMsg",T.ask.msg)
p("bcall",dump({n=T.dp.pulls,asked=T.dp.asked},1),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
B.post("info2",table.concat(o,"\n")) print(B.me,"ok")
