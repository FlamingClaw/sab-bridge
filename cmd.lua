--id:1798529429337
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local DUR=235
local SS,TM,HX,PF,QX,EV,C=S.S,S.TM,S.HX,S.PF,S.QX,S.EV,S.CFG
local out={} local t0=os.clock() local last={}
local function e(f,v) out[#out+1]=("%d|%s|%s"):format((os.clock()-t0)*100,f,tostring(v)) end
local function ch(f,v) v=tostring(v) if last[f]~=v then last[f]=v e(f,v) end end
local function att(k) return LP:GetAttribute(k) end
local function key(n) return (tostring(n):lower():gsub("butter$","")) end
local plots,mine={},S.S.plot
local function spots() plots={} for _,p in ipairs(workspace.Plots:GetChildren()) do local ok,c=pcall(function() return p:GetPivot().Position end) if ok then plots[#plots+1]={p.Name,c,p==mine} end end end
spots()
local lv,wh=QX.lever() local pad=mine and mine:FindFirstChild("RolledSquishyPlaceHolder")
local function where(pos)
 if wh and wh.Parent and (pos-wh.Position).Magnitude<9 then return "lever" end
 if pad and (pos-pad.Position).Magnitude<9 then return "pad" end
 local b,bd,m for _,p in ipairs(plots) do local d=((pos-p[2])*Vector3.new(1,0,1)).Magnitude if not bd or d<bd then b,bd,m=p[1],d,p[3] end end
 return (m and "own" or "plot"..tostring(b))..((PF.hold and "*") or "")
end
e("ver",("%s v%s churn %s fps %.0f role %s"):format(LP.Name,tostring(T.version),tostring(S.U and S.U.kit),PF.fps or 0,tostring(T.role)))
e("cfg",("Help=%s Every=%s Collect=%s Ghost=%s GH=%s NoWax=%s BuyGap=%s Confirm=%s tNormal=%s tWax=%s tFull=%s tGlaze=%s AutoRoll=%s zap=%s"):format(tostring(C.Help),tostring(C.Every),tostring(C.Collect),tostring(C.Ghost),tostring(C.GhostHelps),tostring(C.NoWax),tostring(C.BuyGap),tostring(C.Confirm),tostring(C.TeamNormal),tostring(C.TeamWax),tostring(C.TeamFull),tostring(C.TeamGlaze),tostring(C.AutoRoll),(function() local o="" for k,v in pairs(SS.zap or {}) do o=o..k..":"..tostring(v).."," end return o end)()))
e("team",("dw n=%s base=%s live=%s tier=%s full=%s fill=%s/%s mode=%s quests=%s"):format(tostring(T.dw.n),tostring(T.dw.base),tostring(T.dw.live),tostring(T.dw.tier),tostring(T.full),tostring(T.fill.best),tostring(T.fill.cap),tostring(T.mode),tostring(T.clan.open)))
for i,t in ipairs(T.DW_TIERS) do local q={} for k in pairs(t.keys) do q[#q+1]=k end e("tier",i.." secs "..tostring(t.secs).." n"..#q.." "..table.concat(q,","):sub(1,140)) end
do local q={} for k in pairs(C.Targets) do q[#q+1]=k end table.sort(q) e("tg",#q.." "..table.concat(q,","):sub(1,400)) end
e("fill",("best %s glazed %s cap %s crateDue %s fps cap %s share main=%s DS=%s keep=%s"):format(tostring(T.fill.best),tostring(T.fill.glazed),tostring(T.fill.cap),tostring(C.Crates),tostring(C.Fps or C.FpsCap),tostring(T.dw.base),tostring(T.DS_MAINGLAZE),tostring(T.FLEXKEEP and T.FLEXKEEP.main)))
local logN,TL=SS.logN or 0,#T.log local tl=T.log[1] local tlast=T.log[#T.log]
local own={} local n=0 local gaps,lastS=0,os.clock() local slow=0
local rolls=0
local c0=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(a) rolls=rolls+1 end)
local pos0
while os.clock()-t0<DUR do
 n=n+1
 local nw=os.clock() if nw-lastS>0.5 then e("lag",("%.2f"):format(nw-lastS)) end lastS=nw
 pcall(function()
 if getgenv().SAB_TEAM~=T or getgenv().SAB~=S then e("RELOAD",tostring(getgenv().SAB_TEAM and getgenv().SAB_TEAM.version)) T=getgenv().SAB_TEAM S=getgenv().SAB SS,TM,HX,PF,QX,EV,C=S.S,S.TM,S.HX,S.PF,S.QX,S.EV,S.CFG tlast=T.log[#T.log] logN=SS.logN or 0 end
 ch("P",att("PetPullCount") or 0) ch("R",rolls)
 ch("h",att("SquishyEquipped") or "") ch("W",att("WaxingCount") or 0)
 ch("run",SS.running) ch("b",SS.busy and SS.busyText or "")
 ch("s",(tostring(SS.reason):gsub("[%d%.]+","#")):sub(1,90))
 ch("n",T.stepName) ch("cur",TM.cur) ch("want",TM.want) ch("ed",TM.editing==true)
 ch("gz",TM.glazeFor~=nil and "for" or (TM.glazeSoon() and "tail" or ""))
 ch("tk",C.Targets.cookie==true) ch("dn",("%s/%s/%s/x%s/i%s"):format(tostring(T.dw.live),tostring(T.dw.n),tostring(T.dw.base),tostring(T.fx.extra),tostring(T.fx.idle))) ch("dw",T.dw.want) ch("ta",("%.1f"):format(T.tickAt or 0)) ch("sh",T.fx.short)
 ch("dp",T.dp.pulls) ch("hu",T.hu.pulls) ch("un",T.unstick.pulls)
 ch("hn",HX.n) ch("hw",HX.waits or 0) ch("hk",HX.skipN)
 ch("pl",SS.placed) ch("bo",SS.bought) ch("bm",SS.buyMiss or 0) ch("pf",SS.placeFails) ch("co",SS.collected)
 ch("gf",T.gifts) ch("gv",T.giving~=nil) ch("trd",T.tr.active)
 ch("lev",lv and lv.Parent and lv.Enabled) ch("arp",tostring(att("AutoRollOn")).."/"..tostring(att("AutoRollPaused")))
 local hrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
 if hrp then local p=hrp.Position if pos0==nil or (p-pos0).Magnitude>6 then e("J",("%s,%d,%d,%d"):format(where(p),p.X,p.Y,p.Z)) end pos0=p end
 if n%5==0 then local a,r=T.freeStations() ch("f",a.."/"..r) local pn=T.padName() local tg=pn and C.Targets[key(pn)] ch("pad",tg and pn or "") end
 if (SS.logN or 0)>logN then local k=(SS.logN or 0)-logN logN=SS.logN for i=math.max(1,#S.logAll-k+1),#S.logAll do e("LC",tostring(S.logAll[i]):sub(1,150)) end end
 if T.log[#T.log]~=tlast then local i=#T.log while i>0 and T.log[i]~=tlast and #T.log-i<8 do i=i-1 end for j=i+1,#T.log do e("LT",tostring(T.log[j]):sub(1,170)) end tlast=T.log[#T.log] end
 if n%25==0 then
  ch("hl",#HX.list()) ch("mode",(tostring(T.mode):gsub("%d+","#")):sub(1,110)) ch("mem",math.floor((PF.mem or 0)/100)) ch("fps",math.floor((PF.fps or 0)/5)*5)
  local seen={} for _,st in ipairs(mine.WaxStations:GetChildren()) do local id=st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") if id then seen[id]=true local hs=0 for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do hs=hs+1 end local o=own[id] if not o then local nm="?" local ph=st:FindFirstChild("SquishyPlaceHolder") for _,c in ipairs(ph and ph:GetChildren() or {}) do if c:IsA("Model") then nm=c.Name break end end own[id]={n=nm,t=os.clock(),h=hs,st=st.Name} e("ws",("%s,%s,%s,%s,%s,%s"):format(st.Name,nm,tostring(st:GetAttribute("PourLong")),tostring(TM.left(st)),hs,tostring(st:GetAttribute("PourEnd") and math.floor(st:GetAttribute("PourEnd")-S.PX.srv())))) elseif hs~=o.h then o.h=hs e("wh",o.st..","..hs) end end end
  for id,o in pairs(own) do if not seen[id] and not o.done then o.done=true e("wd",("%s,%s,%d,%.0f"):format(o.st,o.n,o.h,os.clock()-o.t)) end end
 end
 end)
 task.wait()
end c0:Disconnect()
e("end",n)
print("@@"..LP.Name.." "..os.date("%H:%M:%S").."\n"..table.concat(out,"\n"))
