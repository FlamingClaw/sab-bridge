--id:1798894265827
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
-- read only: 400 s sampler of this account's own stations, kept in getgenv().WHO, ends by itself
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local S,HX,TM,C=SAB.S,SAB.HX,SAB.TM,SAB.CFG local LP=game.Players.LocalPlayer
local id={} local O={id=id,t0=os.clock(),P={},idle={},act={},bl=0,bn=0,hx0=HX.n,w0=HX.waits or 0,r0=LP:GetAttribute("Rolls") or 0,pp0=LP:GetAttribute("PetPullCount") or 0,n=0,dt=0,idleS=0,gaps={},lastEnd={}} G.WHO=O
local function srv() return workspace:GetServerTimeNow() end
local function der() local ok,v=pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end) local o={} if ok and v.data and v.data.gw then for _,p in ipairs(v.data.gw.derby.points or {}) do o[tostring(p.u)]=p.k end end return o end
if T.role=="main" then O.d0=der() O.dt0=os.clock() end
task.spawn(function() local last=os.clock() local i=0
 while G.WHO==O and os.clock()-O.t0<400 do local now=os.clock() local d=now-last last=now i=i+1 O.n=i O.dt=O.dt+d
  pcall(function()
  local b=S.busy and tostring(S.busyText) or ("-"..tostring(S.reason):sub(1,28)) O.act[b]=(O.act[b] or 0)+d
  local e=0
  for _,st in ipairs(S.plot.WaxStations:GetChildren()) do local nm=st.Name
   if st:GetAttribute("HasSquishy") then local p=tostring(st:GetAttribute("PourId") or "?") local r=O.P[p]
    if not r then r={t=now-O.t0,nm=T.waxName(st),left0=(st:GetAttribute("PourEnd") or 0)-srv(),old=i<4,st=nm,h={},long=st:GetAttribute("PourLong")} O.P[p]=r if O.lastEnd[nm] then O.gaps[#O.gaps+1]=now-O.lastEnd[nm] O.lastEnd[nm]=nil end end
    if not r.nm then r.nm=T.waxName(st) end r.last=now-O.t0 r.left=(st:GetAttribute("PourEnd") or 0)-srv() r.full=st:GetAttribute("PourFull") r.long=st:GetAttribute("PourLong")
    local k=0 for u in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do k=k+1 if not r.h[k] then r.h[k]={now-O.t0,u} end end
   else e=e+1 if not O.lastEnd[nm] then O.lastEnd[nm]=now end end end
  O.idleS=O.idleS+e*d if e>0 then local h=LP:GetAttribute("SquishyEquipped") local key=(h and h~="") and "held "..h.."|"..b or b O.idle[key]=(O.idle[key] or 0)+e*d end
  if i%8==0 then local L=HX._origList() O.bn=O.bn+1 O.bl=O.bl+#L end
  end) task.wait(0.25) end
 if T.role=="main" then O.d1=der() O.dt1=os.clock() end O.done=true end)
local st=S.plot.WaxStations:GetChildren()[1] local a={} for k,v in pairs(st:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end print(B.me,"v"..T.version,T.role,"stack",tostring(T.fill.inStack).."/"..tostring(T.fill.best),"D.n",T.dw.n,"live",T.dw.live,"placed",T.dw.placed,"helps",T.dw.helped,"tier",T.dw.tier,"msg",T.dw.msg) print(table.concat(a," "))
local w={} for _,k in ipairs({"GuildUpWax","WaxStations","SharedWax","FriendBoost","RollSpeed"}) do w[#w+1]=k.."="..tostring(LP:GetAttribute(k)) end
local ok,m=pcall(function() return require(game.ReplicatedStorage.Modules.GamepassPerks).getWaxPassMult(LP) end) print(table.concat(w," "),"passmult",tostring(m),"fps",math.floor(1/task.wait()),"calls helpedAll",T.calls.helpedAll,"single",T.calls.single,"sent",T.calls.sent)
local wb={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("wax") or l:find("boost") or l:find("potion") or l:find("headstart") or l:find("social") then wb[#wb+1]=k.."="..tostring(v):sub(1,40) end end table.sort(wb) print(table.concat(wb," "):sub(1,290)) print(table.concat(wb," "):sub(291,580))
