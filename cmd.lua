--id:1798203486441
--to:Lightning_God121
-- experiment on Lightning_God121 only: up to 8 Legendary waxes on idle stations, 12 min at most, ends itself
local G=getgenv() local LP=game.Players.LocalPlayer
if LP.Name~="Lightning_God121" then print("not me") return end
local SAB,T=G.SAB,G.SAB_TEAM local S,C=SAB.S,SAB.CFG
if G.DEXP then G.DEXP.stop=true end
local X={stop=false,log={},seen={},n=0,t0=os.time()} G.DEXP=X
local L={gummy="GummyButter",dubai="DubaiButter",tanghulu="TanghuluButter",blossom="BlossomButter",cookie="CookieButter",spicy="SpicyButter"}
local function log(s) if #X.log<300 then X.log[#X.log+1]=(os.time()-X.t0).."s "..s end end
local ws=S.plot.WaxStations
local names={} for _,v in pairs(L) do names[v]=true end
local function butter(st) local ph=st:FindFirstChild("SquishyPlaceHolder") if ph then for _,c in ipairs(ph:GetChildren()) do if names[c.Name] then return c.Name end end end end
local function inv() local ok,st=pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State") end)
 st=ok and type(st)=="table" and st.state or {} local tot,h=0,{} for _,e in ipairs(st.stored or {}) do tot=tot+(e.count or 1) if names[e.name] then h[#h+1]=e.name.."/"..tostring(e.glaze).."="..e.count end end
 local best,cheap=0,0 for _,e in ipairs(st.entries or {}) do if e.name=="FrostedAnimalCookieButter" then best=best+1 end if names[e.name] then cheap=cheap+1 end end
 return "inv="..tot.." ["..table.concat(h," ").."] stack="..#(st.entries or {}).." best="..best.." cheapInStack="..cheap end
X.inv=inv
log("start "..inv())
local held0
local c1=LP:GetAttributeChangedSignal("SquishyEquipped"):Connect(function() log("held -> "..tostring(LP:GetAttribute("SquishyEquipped"))) end)
task.spawn(function()
 local lastPulls=T.dp.pulls
 while not X.stop and os.time()-X.t0<1500 do
  local cheap,busy=0,0
  for _,st in ipairs(ws:GetChildren()) do
   if st:GetAttribute("HasSquishy") then busy=busy+1 local b=butter(st) local id=st:GetAttribute("PourId")
    if b then cheap=cheap+1 if id and not X.seen[id] then X.seen[id]={st=st,b=b,t=os.time()} X.n=X.n+1 log(("placed %s on %s: left %ds long=%s busy=%d pulls=%d"):format(b,st.Name,(st:GetAttribute("PourEnd") or 0)-os.time(),tostring(st:GetAttribute("PourLong")),busy,T.dp.pulls)) end end
   end
  end
  for id,e in pairs(X.seen) do if not e.done then
    local h=tostring(e.st:GetAttribute("Helpers") or "")
    if e.st:GetAttribute("PourId")~=id then e.done=true log("finished "..e.b.." on "..e.st.Name.." after "..(os.time()-e.t).."s helpers "..tostring(e.h).." | "..inv())
    elseif h~=e.h then e.h=h log("helpers "..e.b.." "..e.st.Name.." = "..h.." left "..math.floor((e.st:GetAttribute("PourEnd") or 0)-os.time())) end end end
  if X.n<8 and os.time()-X.t0<720 and busy<20 then for k in pairs(L) do C.Targets[k]=true end X.on=true
  elseif X.on then X.on=false for k in pairs(L) do C.Targets[k]=nil end log("targets off") end
  task.wait(0.05)
 end
 c1:Disconnect() log("end "..inv()) X.over=true
end)
print(B.me,"exp on",#ws:GetChildren(),tostring(C.SellJunk),tostring(C.NoWax))
