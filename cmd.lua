--id:1798894130957
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
-- read-only, for dev/daily_check.sh: health of every account, Derby and quests. Lines are tab separated, first field = kind.
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
if not (S and T) then print("ACC",B.me,"NO FARM") return end
local function p(f,...) local ok,a,b=pcall(f,...) if ok then return tostring(a)..(b~=nil and "/"..tostring(b) or "") end return "ERR" end
local fr,t0=0,os.clock() local c=game:GetService("RunService").Heartbeat:Connect(function() fr=fr+1 end) task.wait(6) c:Disconnect()
local lim={} for _,l in ipairs(T.log) do l=tostring(l) if l:find("FROZEN") or l:find("REOPEN") or l:lower():find("error") or l:find("attempt") or l:find("unattached") or l:find("erver is full") then lim[#lim+1]=l:sub(1,150) end end
print("ACC",B.me,"v"..tostring(T.version),"run="..tostring(S.S.running),"srv="..p(T.serverKind),"job="..game.JobId:sub(1,8),"place="..game.PlaceVersion,("fps=%.1f"):format(fr/(os.clock()-t0)),"farmMB="..math.floor(S.PF.memReal or 0),"free="..p(T.freeStations),"stack="..tostring(T.fill.best).."/"..tostring(T.fill.cap),"quests="..tostring(T.clan.done).."/"..tostring(T.clan.n),"questreset="..os.date("%H:%M",T.clan.resetsAt or 0),"uiErrs="..tostring(S.S.uiErrs),"robuxBlocked="..tostring(S.NR and S.NR.n),"farmSince="..tostring(T.log[1]):sub(1,8),"mode="..tostring(T.mode):sub(1,50))
for i=math.max(1,#lim-5),#lim do print("LOG",B.me,lim[i]) end
if T.role=="main" then
  local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
  local ok,v=pcall(function() return R:InvokeServer("state") end) local d=ok and v.data and v.data.gw and v.data.gw.derby
  if d then print("RACE","league="..tostring(d.leagueName),"over="..tostring(d.over),"endsAt="..tostring(d.endsAt),"week="..tostring(v.data.gw.week),"live="..tostring(d.score),"now="..os.time())
    for i,x in ipairs(d.standings or {}) do if i<=3 then print("HEAT",i,x.nm,x.s) end end
    for _,x in ipairs(d.points or {}) do local k={} for a,b in pairs(type(x.k)=="table" and x.k or {}) do k[#k+1]=a..b end table.sort(k) print("PTS",tostring(x.u),tostring(x.d),table.concat(k," ")) end end
  local ok2,t=pcall(function() return R:InvokeServer("gw","top") end) local D=ok2 and type(t)=="table" and (t.data or t) or {}
  for i,x in ipairs(D.rows or {}) do if i<=6 or tostring(x.nm)=="Dawg" then print("TOP",i,tostring(x.nm),tostring(x.s)) end end
  for _,n in ipairs({"log","helper"}) do local o,b=pcall(readfile,"SAB/closer/"..n..".txt") if o then for l in tostring(b):sub(-900):gmatch("[^\r\n]+") do print("CLOSER",n,l:sub(1,130)) end end end
  local n=0 for _,x in pairs(require(game.ReplicatedStorage.Modules.SquishyInfo)) do if type(x)=="table" and x.income then n=n+1 end end print("GAME","butters="..n,"best="..tostring(T.BEST))
end
