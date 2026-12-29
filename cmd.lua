--id:1798524027620
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
if B.me=="o_oFlame3" then print("FILE",tostring(select(2,pcall(readfile,"SAB/team_derbyshare.txt")))) end
local v=game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State") local st=v and v.state or {} local c,z={},{}
for _,e in ipairs(st.entries or {}) do local k=(e.name or "?"):gsub("Butter$","").."/"..tostring(e.glaze or "") c[k]=(c[k] or 0)+(tonumber(e.count) or 1) end
for _,e in ipairs(st.stored or {}) do local k=(e.name or "?"):gsub("Butter$","").."/"..tostring(e.glaze or "") z[k]=(z[k] or 0)+(tonumber(e.count) or 1) end
local function f(t) local o={} for k,n in pairs(t) do o[#o+1]=k.."="..n end table.sort(o) return table.concat(o," ") end
print(B.me,os.date("%H:%M:%S"),"cap",tostring(st.capacity),"entries",#(st.entries or {}),"STACK",f(c)) print("STORED",f(z):sub(1,500))
local w=game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") for _,x in ipairs(w.data.tasks.list or {}) do if not x.done then print("open",x.id,tostring(x.progress).."/"..tostring(x.goal),tostring(x.desc)) end end print("quests",T.clan.done.."/"..T.clan.n)
local ne={} for i=1,#T.log do local l=tostring(T.log[i]) if l:lower():find("error") or l:find("attempt") then ne[#ne+1]=l:sub(1,120) end end for i=1,#S.logAll do local l=tostring(S.logAll[i]) if l:find("ERR") or l:lower():find("error") or l:find("attempt to") then ne[#ne+1]=l:sub(1,120) end end print("errors",#ne,table.concat(ne," | "))
local e,r=T.freeStations() print("dw",T.dw.live.."/"..T.dw.n,"tier",T.dw.tier,"free",r,"placed",T.dw.placed,"helps",T.dw.helped,"MEM",math.floor(game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Internal)),"seenFN",tostring(T.ask.seen.firenoodles),"total",T.ask.total)
