--id:1798926012501
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local now=workspace:GetServerTimeNow()
local s=S.S
local st,bst,first=0,0,nil
for _,l in ipairs(T.log or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:find("not bought in") then st=st+1 if l:find("BananaSplit") then bst=bst+1 first=first or l:sub(1,8) end end end
print(B.me,os.date("%H:%M:%S"),"S.rolls",s.rolls,"bought",s.bought,"placed",s.placed,"waxed",tostring(s.waxed),"stacked",tostring(s.stacked),"upS",math.floor(os.clock()-T.loadedAt),"stuckAll",st,"stuckBanana",bst,"first",tostring(first),"teamlog",#T.log,"bananaLive",tostring(T.fill.inStack))
local ids=0 for _ in pairs(T.dw.ids) do ids=ids+1 end
print("  ql fast",tostring(T.ql.fast),"rates",tostring(T.rates and T.rates.text),"flamed rate",tostring(T.rates and T.rates.dph))
local si={} for k,v in pairs(s) do if type(v)=="number" and v<1e7 and v>0 then si[#si+1]=k.."="..math.floor(v*10)/10 end end table.sort(si) print("  S",table.concat(si," "):sub(1,480))
local ws=s.plot and s.plot:FindFirstChild("WaxStations") local o={}
for _,x in ipairs(ws and ws:GetChildren() or {}) do if x:GetAttribute("HasSquishy") then local n=T.waxName(x) o[#o+1]=(n or "?"):gsub("Butter","").." "..math.floor((tonumber(x:GetAttribute("PourEnd")) or 0)-now).."s h"..select(2,tostring(x:GetAttribute("Helpers") or ""):gsub("%d+","")) end end
print("  ST",table.concat(o," | "):sub(1,480))
local d=S.PX.data() or {} local w={} for _,p in ipairs(d.pets or {}) do if p.equipped or p.worn or p.slot then w[#w+1]=tostring(p.kind or p.name or p.id)..(p.huge and "(H)" or "") end end print("  PETS",table.concat(w,","):sub(1,300),"team",tostring(T.petTeam or T.team or ""))
if T.role=="main" then local r=RS.Remotes.ClanRequest local ok,v=pcall(function() return r:InvokeServer("state") end) local dd=ok and v and v.data and v.data.gw and v.data.gw.derby if dd then local q={} for k2,v2 in pairs(dd) do if type(v2)~="table" then q[#q+1]=k2.."="..tostring(v2) end end print("  DERBY",table.concat(q," "):sub(1,480)) for i,x in ipairs(dd.standings or {}) do if i<=4 then local z={} for a,b in pairs(x) do z[#z+1]=a.."="..tostring(b) end print("   ",table.concat(z," "):sub(1,200)) end end end end
