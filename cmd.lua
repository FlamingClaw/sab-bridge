--id:1798204908437
--to:Trashgame6o9o
if B.me~="Trashgame6o9o" then return end
if getgenv().GLX then getgenv().GLX.stop("enough3") end
do
-- in-memory hot patch (CHURN v42): glaze team stays on 7 s after a station clears (the butter lands on the
-- stack ~3.7 s after, and THAT is when the glaze is rolled). Undo: getgenv().SAB.TM.tick = getgenv().SAB.TM._gt0
local TM=getgenv().SAB.TM local tk=(type(tick)=="function") and tick or os.clock
TM._gt0=TM._gt0 or TM.tick
local o=TM._gt0
TM.tick=function(...)
  local g=TM.glazeFor
  local r=o(...)
  if g and TM.glazeFor~=g then local s=g.st if not(s.Parent and s:GetAttribute("HasSquishy") and s:GetAttribute("PourId")==g.id) then TM.tailTo=tk()+7 end end
  if TM.tailTo and tk()<TM.tailTo then TM.afterUntil=math.max(TM.afterUntil or 0,TM.tailTo) end
  return r
end
print(B.me,"glaze tail on")
end
-- Trashgame6o9o only: glaze timing experiment (in-memory, self-restoring)
if B.me~="Trashgame6o9o" then print("not me") return end
local G=getgenv() local SAB,T,LP=G.SAB,G.SAB_TEAM,game.Players.LocalPlayer
if G.GLX and G.GLX.stop then pcall(G.GLX.stop,"replaced") end
local RS=game.ReplicatedStorage
local SI=require(RS.Modules.SquishyInfo)
local X={alive=true,t0=os.clock(),w={},log={},phase="A",luck0=100,range=LP:GetAttribute("LuckRange"),
  gp0=G.SAB_GLAZEPLACE,gl0=G.SAB_GLAZELEAD,want0=SAB.IX.want,ahead={},names={},hist={}} G.GLX=X
local function L(...) local t=table.pack(...) for i=1,t.n do t[i]=tostring(t[i]) end X.log[#X.log+1]=("%.1f "):format(os.clock()-X.t0)..table.concat(t," ") end
X.L=L
for n,v in pairs(SI) do if type(v)=="table" and (v.rarity=="Rare" or v.rarity=="Common") then for k,nm in pairs(SAB.IX.roll or {}) do if nm==n then X.names[k]=true end end end end for _,k in ipairs({"salted","sugar","chocolate","peanut"}) do X.names[k]=true end
SAB.IX.want=function(k) if X.alive and X.names[k] and X.phase~="rest" then return true end return X.want0(k) end
X.stop0=nil
local slider=RS.Remotes.LuckSlider
X.off=SAB.CFG.TeamFull
function X.sched() -- random blocks of 12-26 s: glaze team / full team
  local t=os.clock() if not X.bl or t>=X.bl then X.on=not X.on if math.random()<0.25 then X.on=not X.on end X.bl=t+math.random(12,26) end
  return X.on and SAB.CFG.TeamGlaze or X.off
end
X.pt0=SAB.TM.placeTeam
SAB.TM.placeTeam=function() if X.alive and X.phase=="R" then local c=SAB.TM.current() return c~="" and c or X.sched() end return X.pt0() end
X.tick0=SAB.TM._glx0 or SAB.TM.tick SAB.TM._glx0=X.tick0
SAB.TM.tick=function(...)
  if X.alive and X.phase=="R" then
    local TM=SAB.TM TM.list=TM.waxes() TM.glazeFor=nil
    local g=X.sched()
    
    TM.want=g TM.cur=TM.current(nil,g) return
  end
  return X.tick0(...)
end
function X.stop(why)
  if not X.alive then return end X.alive=false SAB.TM.placeTeam=X.pt0 SAB.TM.tick=X.tick0 SAB.TM._glx0=nil
  SAB.IX.want=X.want0 G.SAB_GLAZEPLACE=X.gp0 G.SAB_GLAZELEAD=X.gl0
  slider:FireServer(X.luck0 or 100) L("STOP",why,"luck back",X.luck0)
end
function X.setPhase(p)
  X.phase=p
  if p=="A" then G.SAB_GLAZEPLACE=true G.SAB_GLAZELEAD=0        -- glaze team while placing only
  elseif p=="B" then G.SAB_GLAZEPLACE=nil G.SAB_GLAZELEAD=20     -- glaze team at the finish only
  elseif p=="V" then G.SAB_GLAZEPLACE=nil G.SAB_GLAZELEAD=8 elseif p=="R" then G.SAB_GLAZEPLACE=nil G.SAB_GLAZELEAD=0      -- glaze team all the time (TM.tick wrapped)
  else G.SAB_GLAZEPLACE=X.gp0 G.SAB_GLAZELEAD=X.gl0 end
  L("PHASE",p)
end
local function stock()
  local ok,r=pcall(function() return RS.Remotes.EditStack:InvokeServer("State",nil) end)
  if not(ok and type(r)=="table" and r.state) then return nil end
  local c={}
  for _,e in ipairs(r.state.stored or {}) do local k=e.name.."|"..tostring(e.glaze or "") c[k]=(c[k] or 0)+(tonumber(e.count) or 1) end
  for _,e in ipairs(r.state.entries or {}) do local k="S:"..e.name.."|"..tostring(e.glaze or "") c[k]=(c[k] or 0)+1 end
  return c
end
X.stock=stock X.last=stock()
local function bonus() return tonumber(LP:GetAttribute("PetGlazeBonus")) or 0 end
local ws=SAB.S.plot:FindFirstChild("WaxStations")
X.cur={}
for _,st in ipairs(ws:GetChildren()) do if st:GetAttribute("PourId") then X.cur[st]={id=st:GetAttribute("PourId"),old=true} end end
X.dirty=nil
local bh={} -- recent bonus history
task.spawn(function()
  while X.alive or (X.tail and os.clock()<X.tail) do
    local t=os.clock()-X.t0 local b=bonus() if b~=X.hb then X.hb=b X.hist[#X.hist+1]=('%.2f:%.3f:%.3f'):format(t,b,tonumber(LP:GetAttribute('PetGlazeUp')) or 0) end
    for _,st in ipairs(ws:GetChildren()) do
      local id=st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") or nil
      local c=X.cur[st]
      if c and c.id~=id then
        if not c.old then c.tf=t c.bf=c.bl or b c.bf2=b c.ph2=X.phase X.w[#X.w+1]=c X.dirty=X.dirty or (os.clock()+1.5) end
        X.cur[st]=nil c=nil
      end
      if id and not c then
        local ph,nm=st:FindFirstChild("SquishyPlaceHolder"),nil
        if ph then for _,m in ipairs(ph:GetChildren()) do if m:IsA("Model") then nm=m.Name end end end
        c={id=id,st=st.Name,tp=t,bp=b,bpp=X.b1 or b,ph=X.phase,name=nm,dur=(tonumber(st:GetAttribute("PourEnd")) or 0)-workspace:GetServerTimeNow()}
        X.cur[st]=c
      end
      if c then
        c.bl=b
        local ph=st:FindFirstChild("SquishyPlaceHolder")
        if ph then
          if not c.name then for _,m in ipairs(ph:GetChildren()) do if m:IsA("Model") then c.name=m.Name end end end
          local ga=ph:FindFirstChild("GlazeAheadGui")
          if ga and not c.ahead then
            local s="" for _,d in ipairs(ga:GetDescendants()) do if d:IsA("TextLabel") then s=s..d.Text end end
            c.ahead=("%.1f:%s"):format(t-(c.tp or 0),s) X.ahead[#X.ahead+1]=st.Name.." "..tostring(c.name).." "..c.ahead
          end
        end
      end
    end
    X.b1=b
    if (X.w[1] and t-X.w[#X.w].tf<16 and os.clock()>=(X.poll or 0)) then X.dirty=nil X.poll=os.clock()+1.2
      task.spawn(function() local s=stock() if s and X.last then local d={} for k,v in pairs(s) do local q=v-(X.last[k] or 0) if q>0 then d[#d+1]=k.."+"..q end end
        for k,v in pairs(X.last) do local q=(s[k] or 0)-v if q<0 then d[#d+1]=k..q end end
        if #d>0 then L("GOT",table.concat(d,",")) end X.last=s end end)
    end
    task.wait(0.15)
  end
end)
local PLAN={{"R",560},{"rest",70}}
-- discordant arms, 80 s each: T1 = glaze team only AFTER the station clears (until +7.5 s), T2 = glaze team all the time
-- but off the moment a station clears (for 7.5 s)
X.arms={}
X.sched=function()
  local t=os.clock()-X.t0 local arm=(math.floor(t/80)%2==0) and 1 or 2
  if X.arm~=arm then X.arm=arm X.arms[#X.arms+1]=("%.0f:T%d"):format(t,arm) L("ARM",arm) end
  local l=X.w[#X.w] local since=l and (t-l.tf) or 99
  local g if arm==1 then g=since>=1.5 and since<7.5 else g=since<1.5 or since>=7.5 end
  return g and SAB.CFG.TeamGlaze or X.off
end
task.spawn(function() while X.alive do
  if X.phase=="R" then local w=X.sched() if SAB.TM.current(nil,w)~=w then SAB.TM.equip(w) task.wait(0.25) end end
  task.wait(0.07) end end)
X.setPhase(PLAN[1][1]) slider:FireServer(0)
task.spawn(function()
  for i,p in ipairs(PLAN) do if i>1 then if not X.alive then return end X.setPhase(p[1]) end
    local e=os.clock()+p[2] while os.clock()<e do task.wait(0.5) if not X.alive then return end end end
  X.stop("done") X.tail=os.clock()+30
end)
local n={} for k in pairs(X.names) do n[#n+1]=k end
print(B.me,"started luck0",X.luck0,X.range,table.concat(n,","),"free",LP:GetAttribute("WaxStations")-LP:GetAttribute("WaxingCount"))
