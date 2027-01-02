--id:1798894919301
--to:all
local OUT={} getgenv().RLM={done=false,out=OUT} local ME=B.me
task.spawn(function() local okk,er=pcall(function()
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local RS=game:GetService("ReplicatedStorage") local DUR=270
local function key(n) return (tostring(n or ""):lower():gsub("butter$",""):gsub("%W","")) end
local isMain=T.role=="main"
local dwk={} for _,t in ipairs(T.DW_TIERS) do if t.secs<=T.DW_SLOWEST then for k in pairs(t.keys) do dwk[k]=t.rar end end end
local N,leg,best,names=0,0,0,{} local hist={}
local last,lastName,lastFull=nil,nil,nil local aft={fullL={0,0},buyL={0,0},other={0,0}} local bought0=S.S.bought or 0 local bAt=bought0
local c=RS.Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(n) local now=os.clock() n=tostring(n) local k=key(n) local _,real=T.freeStations()
 if last then local d=now-last local b=(S.S.bought or 0)>bAt local w=dwk[lastName] local c=b and aft.buyL or (w and aft.fullL or aft.other) c[1]=c[1]+d c[2]=c[2]+1 end
 N=N+1 if dwk[k] then leg=leg+1 end if k==key(T.BEST or "firenoodles") or k=="firenoodles" then best=best+1 end
 last,lastName,bAt=now,k,S.S.bought or 0 end)
local t0=os.clock() local d0=os.date("%H:%M:%S") local lt=t0 local fs,f0,f1,f3=0,0,0,0 local stale,staleN,nilT=0,0,0 local ps=0 local tick_=0 local lvF,lvS=0,0
local r0=tostring(LP:GetAttribute("AutoRollRules")) local chg,chl=0,{}
while os.clock()-t0<DUR do local now=os.clock() local dt=now-lt lt=now
 local eff,real=T.freeStations() fs=fs+real*dt if real==0 then f0=f0+dt elseif real<=2 then f1=f1+dt else f3=f3+dt end
 if isMain then local rr=tostring(LP:GetAttribute("AutoRollRules")) if rr~=r0 then chg=chg+1 r0=rr if #chl<8 then chl[#chl+1]=os.date("%H:%M:%S").." free"..real.." n"..select(2,rr:gsub("Butter","")) end end
  local want=S.IX.rulesNow() if want==nil then nilT=nilT+dt if rr:find("butters:") then stale=stale+dt end end
  if LP:GetAttribute("AutoRollPaused") then ps=ps+dt end
  lvF=lvF+(T.dw.n or 0)*dt lvS=lvS+(T.dw.live or 0)*dt end
 task.wait(0.1) end c:Disconnect()
local el=os.clock()-t0
local function a(x) return ("n=%d avg %.2fs"):format(x[2],x[2]>0 and x[1]/x[2] or 0) end
OUT[#OUT+1]=ME.." "..d0..(" rolls %.1f/min share-butters %.1f%% of rolls best %d | avg free stations %.2f  time free=0 %.0f%% 1-2 %.0f%% 3+ %.0f%%"):format(N*60/el,leg/math.max(1,N)*100,best,fs/el,f0/el*100,f1/el*100,f3/el*100)
OUT[#OUT+1]="   next roll after: bought "..a(aft.buyL).." | share butter not bought "..a(aft.fullL).." | other "..a(aft.other).." | bought "..((S.S.bought or 0)-bought0).." confirm "..tostring(S.CFG.Confirm).." dw.n "..tostring(T.dw.n)
if isMain then OUT[#OUT+1]=("   rulesNow()=nil %.0fs, of it old butters still set %.0fs | paused %.0fs of %.0f | rule changes %d: %s | share stations wanted %.1f live %.1f"):format(nilT,stale,ps,el,chg,table.concat(chl,"; "),lvF/el,lvS/el) end
end) if not okk then OUT[#OUT+1]="ERR "..tostring(er) end getgenv().RLM.done=true end)
