--id:1798203219658
--to:Trashgame6o9o
-- Trashgame6o9o only: glaze timing experiment (in-memory, self-restoring)
if B.me~="Trashgame6o9o" then print("not me") return end
local G=getgenv() local SAB,T,LP=G.SAB,G.SAB_TEAM,game.Players.LocalPlayer
if G.GLX and G.GLX.stop then pcall(G.GLX.stop,"replaced") end
local RS=game.ReplicatedStorage
local SI=require(RS.Modules.SquishyInfo)
local X={alive=true,t0=os.clock(),w={},log={},phase="A",luck0=LP:GetAttribute("LuckPercent"),range=LP:GetAttribute("LuckRange"),
  gp0=G.SAB_GLAZEPLACE,gl0=G.SAB_GLAZELEAD,want0=SAB.IX.want,ahead={},names={}} G.GLX=X
local function L(...) local t=table.pack(...) for i=1,t.n do t[i]=tostring(t[i]) end X.log[#X.log+1]=("%.1f "):format(os.clock()-X.t0)..table.concat(t," ") end
X.L=L
for n,v in pairs(SI) do if type(v)=="table" and v.rarity=="Rare" then for k,nm in pairs(SAB.IX.roll or {}) do if nm==n then X.names[k]=true end end end end
SAB.IX.want=function(k) if X.alive and X.names[k] and X.phase~="rest" then return true end return X.want0(k) end
local slider=RS.Remotes.LuckSlider
function X.stop(why)
  if not X.alive then return end X.alive=false
  SAB.IX.want=X.want0 G.SAB_GLAZEPLACE=X.gp0 G.SAB_GLAZELEAD=X.gl0
  slider:FireServer(X.luck0 or 100) L("STOP",why,"luck back",X.luck0)
end
function X.setPhase(p)
  X.phase=p
  if p=="A" then G.SAB_GLAZEPLACE=true G.SAB_GLAZELEAD=0        -- glaze team while placing only
  elseif p=="B" then G.SAB_GLAZEPLACE=nil G.SAB_GLAZELEAD=20     -- glaze team at the finish only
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
    local t=os.clock()-X.t0 local b=bonus()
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
    if X.dirty and os.clock()>=X.dirty then X.dirty=nil
      task.spawn(function() local s=stock() if s and X.last then local d={} for k,v in pairs(s) do local q=v-(X.last[k] or 0) if q>0 then d[#d+1]=k.."+"..q end end
        for k,v in pairs(X.last) do local q=(s[k] or 0)-v if q<0 then d[#d+1]=k..q end end
        L("GOT",table.concat(d,",")) X.last=s end end)
    end
    task.wait(0.15)
  end
end)
X.setPhase("A") slider:FireServer(0)
task.spawn(function()
  task.wait(1) L("luck",LP:GetAttribute("LuckPercent"),"range",LP:GetAttribute("LuckRange"))
  task.wait(330) if not X.alive then return end X.setPhase("rest") task.wait(75) if not X.alive then return end
  X.setPhase("B") task.wait(330) if not X.alive then return end X.setPhase("rest") task.wait(80) X.stop("done") X.tail=os.clock()+30
end)
local n={} for k in pairs(X.names) do n[#n+1]=k end
print(B.me,"started luck0",X.luck0,X.range,table.concat(n,","),"free",LP:GetAttribute("WaxStations")-LP:GetAttribute("WaxingCount"))
