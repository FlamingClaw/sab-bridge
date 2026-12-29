--id:1798523246468
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local h=game:GetService("HttpService") local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local t=v.data.tasks
print(B.me,os.date("%H:%M:%S"),"done",T.clan.done.."/"..T.clan.n,"best",tostring(T.BEST),"allDone",tostring(t.bonus),"cash",tostring(LP:GetAttribute("Cash") or LP:GetAttribute("Money")))
for _,x in ipairs(t.list or {}) do print("Q",x.done and "DONE" or "open",tostring(x.id),tostring(x.kind),tostring(x.progress).."/"..tostring(x.goal),tostring(x.desc or x.text)) end
local a=LP:GetAttributes() local o={} for k,x in pairs(a) do if type(x)~="table" and #tostring(x)<40 then o[#o+1]=k.."="..tostring(x) end end table.sort(o) if B.me=="o_oFlame3" then print("ATTR",table.concat(o," "):sub(1,2500)) end
print("g",tostring(T.g.msg),"gives",tostring(T.g.gives),"buys",tostring(T.g.buys),"HX",tostring(S.HX.msg),"shared",tostring(T.mode):sub(1,150))
local L=S.S.logAll or {} for i=1,#L do local l=L[i] l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:lower():find("quest") or l:lower():find("sold") or l:lower():find("sell") or l:find("ERR") or l:lower():find("refused") or l:lower():find("fail") then print("L",l:sub(1,170)) end end
for i=1,#T.log do local l=tostring(T.log[i]) if l:lower():find("quest") or l:lower():find("guild") or l:lower():find("sold") or l:lower():find("stuck") or l:lower():find("refused") or l:lower():find("error") then print("t",l:sub(1,170)) end end
