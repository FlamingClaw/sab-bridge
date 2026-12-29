--id:1798577525232
--to:o_oFlame3,trashgame6o9,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
print(B.me,os.date("%H:%M:%S"),"free",table.concat({T.freeStations()},"/"),"waxing",tostring(LP:GetAttribute("WaxingCount")),"pulls",tostring(T.unstick.pulls),"share",tostring(T.dw.share),"dwon",tostring(T.dw.on),"dm",tostring(T.dm.on),"realMB",math.floor(S.PF.memReal or 0),"rolls",tostring(LP:GetAttribute("PetPullCount")))
if T.role=="main" then
local ok,b=pcall(readfile,"SAB/closer/log.txt") if ok then for l in tostring(b):gmatch("[^\n]+") do local t=tonumber(l:match("t=(%d+)")) if t and t>=1798563600 then print("  C",os.date("%H:%M:%S",t),(l:gsub("^.-%)%s*","",1)):sub(1,150)) end end end
local o={} for _,l in ipairs(T.log) do local w=l:match("was stuck %((.-)%) %- pulled") if w then o[#o+1]=l:sub(1,8)..(w=="stopped" and "S" or w:find("not bought") and "W" or "") end end
for i=1,#o,26 do print("  P",table.concat(o," ",i,math.min(i+25,#o))) end
for _,l in ipairs(T.log) do if not l:find("was stuck") then print("  N",l:sub(1,170)) end end
end
