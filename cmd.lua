--id:1798276612775
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local h=game:GetService("HttpService") local G=getgenv() local T=G.SAB_TEAM local LP=game.Players.LocalPlayer
local ok,v=pcall(function() return game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") end)
local d=ok and v and v.data or {} local gw=d.gw or {} local dd=gw.derby or {}
print(B.me,os.time(),"mine",dd.mine,"score",dd.score,"pts",d.points,"card",gw.card and h:JSONEncode(gw.card):sub(1,700) or "nil")
local q={} for _,x in ipairs(d.tasks and d.tasks.list or {}) do q[#q+1]=tostring(x.id or x.kind).." "..tostring(x.progress).."/"..tostring(x.goal)..(x.done and " DONE" or "").." ["..tostring(x.desc).."]" end
print(B.me,"Q",table.concat(q," ; "),"bonus",tostring(d.tasks and d.tasks.bonus),"resets",d.tasks and d.tasks.resetsAt)
if T then
print(B.me,"left",h:JSONEncode(T.clan.left),"rareRar",tostring(T.clan.rareRar),"stored",tostring(T.qs.stored),"want",tostring(T.qs.want),"bank",tostring(T.bankT.msg),"don",T.bankT.donated,"bought",T.bankT.bought,"shopbought",T.g.bought,"save",tostring(G.SAB_TEAM_GUILDSAVE),"xpbuy",tostring(G.SAB and G.SAB.CFG and G.SAB.CFG.GuildXpBuy))
local H=G.SAB_DERBYHIST print(B.me,"dw",tostring(T.dw.on),T.dw.why,"sw",tostring(G.SAB_TEAM_DERBYWAX),"hist",H and #H.list or "nil",H and H.ends,H and H.list[1] and H.list[1].t,H and H.list[1] and H.list[#H.list].t)
for _,l in ipairs(T.log) do local x=tostring(l) local y=x:lower() if y:find("derby") or y:find("guild") or y:find("week") then print(B.me,"LOG",x:sub(1,170)) end end
local ok2,b=pcall(readfile,"SAB/stats/"..LP.Name..".csv") if ok2 then local a={} for l in b:gmatch("[^\n]+") do a[#a+1]=l end print(B.me,"CSV",#a) for i=math.max(1,#a-16),#a do print(B.me,a[i]) end end
end
if LP.Name=="o_oFlame3" then
local function cut(x) local o={} for k,y in pairs(x or {}) do if k~="derby" then o[tostring(k)]=y end end return o end
print("GWREST",h:JSONEncode(cut(gw)):sub(1,3500))
local o={} for k,y in pairs(dd) do if k~="points" then o[tostring(k)]=y end end print("DERBY",h:JSONEncode(o):sub(1,5000))
print("POINTS",h:JSONEncode(dd.points or {}):sub(1,4000))
print("BANK",h:JSONEncode(d.bank or {}):sub(1,4000))
local c={} for k,y in pairs(d.clan or {}) do c[k]=type(y)=="table" and (h:JSONEncode(y)):sub(1,900) or y end print("CLAN",h:JSONEncode(c):sub(1,5000))
local ks={} for k,y in pairs(d) do ks[#ks+1]=k..":"..type(y) end print("KEYS",table.concat(ks," "))
print("NEWS",h:JSONEncode(d.news or {}):sub(1,2500))
end
