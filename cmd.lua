--id:1798895246528
--to:all
local OUT={} getgenv().RLM={done=false,out=OUT} local ME=B.me
task.spawn(function() local okk,er=pcall(function()
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local RS=game:GetService("ReplicatedStorage") local DUR=240 local isMain=T.role=="main"
local function key(n) return (tostring(n or ""):lower():gsub("butter$",""):gsub("%W","")) end
local SI=require(RS.Modules.SquishyInfo)
local N,rar=0,{} local lastRoll=os.clock()
local P,cur={},nil
local function b() return S.S.bought or 0 end
local c=RS.Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(n) local now=os.clock() N=N+1 local r=SI[tostring(n)] and SI[tostring(n)].rarity or "crate" rar[r]=(rar[r] or 0)+1
 if cur then cur.toRoll=now-cur.at cur.b=b()>cur.b0 P[#P+1]=cur cur=nil end lastRoll=now end)
local p=LP:GetAttributeChangedSignal("AutoRollPaused"):Connect(function() if LP:GetAttribute("AutoRollPaused") and not cur then cur={at=os.clock(),b0=b(),pad=tostring(T.padName()),free=select(2,T.freeStations()),since=os.clock()-lastRoll} end end)
local u0,t0,d0=T.unstick.pulls,os.clock(),os.date("%H:%M:%S") local b0=b()
task.wait(DUR) c:Disconnect() p:Disconnect() local el=os.clock()-t0
local o={} for k,v in pairs(rar) do o[#o+1]=k.." "..("%.0f%%"):format(v/N*100) end table.sort(o)
OUT[#OUT+1]=ME.." "..d0..(" rolls %d = %.1f/min bought %d | "):format(N,N*60/el,b()-b0)..table.concat(o,", ")
if isMain then local g={} for _,x in ipairs(P) do local k=x.b and "bought" or (x.free<=0 and "not bought, no station" or "not bought, station free") local q=g[k] or {n=0,t=0,mx=0,s=0} g[k]=q q.n=q.n+1 q.t=q.t+x.toRoll q.s=q.s+x.since q.mx=math.max(q.mx,x.toRoll) end
 for k,q in pairs(g) do OUT[#OUT+1]=("   pause -> next roll: %s n=%d avg %.1fs max %.1fs total %.0fs | roll -> pause %.2fs"):format(k,q.n,q.t/q.n,q.mx,q.t,q.s/q.n) end
 OUT[#OUT+1]="   unstick pulls "..(T.unstick.pulls-u0).." in "..math.floor(el).."s"
 local s="" for i=1,math.min(14,#P) do s=s..P[i].pad:gsub("Butter","").." f"..P[i].free.." "..("%.1f"):format(P[i].toRoll)..(P[i].b and "b" or "").."; " end OUT[#OUT+1]="   "..s:sub(1,380) end
end) if not okk then OUT[#OUT+1]="ERR "..tostring(er) end getgenv().RLM.done=true end)
