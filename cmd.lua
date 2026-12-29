--id:1798523500311
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local L=S.logAll or {} print(B.me,os.date("%H:%M:%S"),"n",#L,"best",tostring(T.BEST),"seenTotal",T.ask.total,"FN on pad",tostring(T.ask.seen.firenoodles),"full",tostring(T.full),"shareAll",tostring(T.shareAll()),"findsShort",tostring(T.fx.short),"fx idle/extra",T.fx.idle.."/"..T.fx.extra,"uptime min",math.floor(workspace.DistributedGameTime/60))
local t=T.takerFor and T.takerFor(T.BEST) print("taker",t and t.name,t and tostring(t.free))
for _,p in ipairs(T.peers()) do if p.fresh then print("peer",p.name,p.role,"free",tostring(p.free),"fill",tostring(p.fill).."/"..tostring(p.fcap),"holding",tostring(p.holding)) end end
local c={} for _,l in ipairs(L) do l=tostring(l) local k=l:gsub("^%d+:%d+:%d+%s*",""):gsub("%d+","#"):sub(1,60) c[k]=(c[k] or 0)+1 end
local o={} for k,v in pairs(c) do o[#o+1]=v.."x "..k end table.sort(o,function(a,b) return tonumber(a:match("^%d+"))>tonumber(b:match("^%d+")) end) print("KINDS",table.concat(o," ; "):sub(1,1500))
for i=math.max(1,#L-22),#L do print("L",tostring(L[i]):sub(1,150)) end
for _,l in ipairs(L) do l=tostring(l) if l:lower():find("err") or l:find("attempt") or l:lower():find("fail") or l:lower():find("refus") then print("E",l:sub(1,180)) end end
print("stats file",tostring(T.stats and T.stats.path), "dmem",math.floor(game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Internal)))
