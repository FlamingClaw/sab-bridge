--id:1798894095762
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
do
local S,T=getgenv().SAB,getgenv().SAB_TEAM local C=T.clan
print(B.me,"guild quests",tostring(C.done).."/"..tostring(C.n),"known",tostring(C.known),"pass rank",tostring(T.pass and T.pass.rank),"next reset",os.date("%H:%M",C.resetsAt or 0),"AutoStart",tostring(S.CFG.AutoStart),"offline-ready",tostring(T.off and T.off.on))
local n,d=0,0 for _,e in ipairs(S.QX.events or {}) do for _,q in ipairs(type(e.st)=="table" and e.st.quests or {}) do n=n+1 if q.done then d=d+1 end end end print("   event quests",d.."/"..n)

end
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
if not T then print(B.me,"NO TEAM") return end
local function p(f,...) local ok,a,b=pcall(f,...) if ok then return tostring(a)..(b~=nil and "/"..tostring(b) or "") end return "ERR "..tostring(a):sub(1,60) end
local fr=0 local c=game:GetService("RunService").Heartbeat:Connect(function() fr=fr+1 end)
local pc0=LP:GetAttribute("PetPullCount") or 0 local t0=os.clock() local fs={} for i=1,6 do fs[#fs+1]=p(T.freeStations) task.wait(3) end local dt=os.clock()-t0 c:Disconnect()
local mb=0 pcall(function() mb=math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()) end)
local er=0 for _,at in ipairs(T.errs or {}) do er=er+1 end
print(B.me,os.date("%H:%M:%S"),"v"..T.version,T.role,"run",tostring(S.S.running),"srv",p(T.serverKind),"job",game.JobId:sub(1,8),"plc",game.PlaceVersion,"players",#game.Players:GetPlayers(),"fps",("%.1f"):format(fr/dt),"PFfps",math.floor(S.PF.fps or 0),"MB",mb,"realMB",math.floor(S.PF.memReal or 0),"up_min",math.floor(time()/60))
print("  mode",tostring(T.mode),"derby",tostring(T.dw.n),"tier",tostring(T.dw.tier),"free x6/18s",table.concat(fs," "),"waxing",tostring(LP:GetAttribute("WaxingCount")),"stack",tostring(T.fill.best),"/",tostring(T.fill.cap),"held",tostring(LP:GetAttribute("SquishyEquipped")),"fzmiss",T.fz.miss,"clan",tostring(T.clan.name),"closer",p(T.closerOn),"reopen",p(T.reopenOn),tostring(T.rc.msg))
print("  errs",er,tostring(T.errLast),"uiErrs",tostring(S.S.uiErrs),"robux",tostring(S.NR and S.NR.n),tostring(getgenv().SAB_NOROBUX and getgenv().SAB_NOROBUX.n),"leverpulls since load",tostring(T.unstick.pulls),"pulls/min",("%.1f"):format(((LP:GetAttribute("PetPullCount") or 0)-pc0)/dt*60))
local r=T.reopenRead and select(2,pcall(T.reopenRead,T.me)) if type(r)=="table" then print("  lastclose",r.closed and os.date("%m-%d %H:%M:%S",r.closed),"back",r.back and r.closed and r.back-r.closed,tostring(r.why)) end
local seen,L={}, {} for _,src in ipairs({S.logAll or {},T.log}) do for _,l in ipairs(src) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if not seen[l] then seen[l]=true L[#L+1]=l end end end
print("  Tlog",#T.log,"from",tostring(T.log[1]):sub(1,8),"to",tostring(T.log[#T.log]):sub(1,8),"logAll",#(S.logAll or {}),"from",tostring((S.logAll or {})[1]):sub(1,8))
local h,kinds={}, {} local ev={}
for _,l in ipairs(L) do local ll=l:lower() if l:find("was stuck") then local k=l:sub(1,2) h[k]=(h[k] or 0)+1 local w=l:match("stuck %((.-)%) %- pulled") or "?" kinds[w]=(kinds[w] or 0)+1
elseif l:find("TEAM v%d") or l:find("FROZEN") or l:find("REOPEN") or ll:find("error") or ll:find("attempt") or l:find("ERR") or ll:find("robux") or ll:find("stall") or ll:find("gave up") or ll:find("stopped") or ll:find("full") then ev[#ev+1]=l end end
local o={} for k,v in pairs(h) do o[#o+1]=k.."h:"..v end table.sort(o) local ko={} for k,v in pairs(kinds) do ko[#ko+1]=v.."x "..k end
print("  STUCK",table.concat(o," ")) print("  why",table.concat(ko,"; "))
for i=math.max(1,#ev-14),#ev do print("  E",ev[i]:sub(1,170)) end
for i=math.max(1,#T.log-3),#T.log do print("  L",T.log[i]:sub(1,150)) end
if T.role=="main" then for _,n in ipairs({"look","log"}) do local ok,b=pcall(readfile,"SAB/closer/"..n..".txt") if ok then print("  "..n..":\n"..tostring(b):sub(-1100)) end end end
