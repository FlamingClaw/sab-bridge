--id:1798882228882
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local t0=1798871400 -- 23:30 local Jan 1
local o,prev={},nil for _,s in ipairs(T.hist and T.hist.list or {}) do if s.t>=t0 then o[#o+1]=os.date("%H:%M",s.t).." "..("%.2g"):format(s.inc or 0).." d"..tostring(s.dpts) end end
local gaps={} for _,s in ipairs(T.hist and T.hist.list or {}) do if prev and s.t-prev>900 then gaps[#gaps+1]=os.date("%d %H:%M",prev).."-"..os.date("%d %H:%M",s.t) end prev=s.t end
print(B.me,os.date("%H:%M:%S"),"n",#(T.hist.list or {}),"gaps>15min",table.concat(gaps," ; "))
for i=1,#o,9 do print("  H",table.concat(o," | ",i,math.min(i+8,#o))) end
print("  realMB",math.floor(S.PF.memReal or 0),"pulls",tostring(T.unstick.pulls),"cap",tostring(T.fill.cap),"glazed",tostring(T.fill.glazed),"free",table.concat({T.freeStations()},"/"))
if T.role=="main" then local ok,b=pcall(readfile,"SAB/closer/log.txt") if ok then for l in tostring(b):gmatch("[^\n]+") do local t=tonumber(l:match("t=(%d+)")) if t and t>=t0 and not l:find("farm_seen=yes") then print("  C",os.date("%H:%M:%S",t),(l:gsub("^.-%)%s*","",1)):sub(1,130)) end end end end
