--id:1798926027325
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer local b,w,st={}, {},0
for _,src in ipairs({S.logAll or {}}) do for _,l in ipairs(src) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) local n=l:match("BOUGHT (.-) for") if n then b[n]=(b[n] or 0)+1 end end end
for _,l in ipairs(T.log) do if tostring(l):find("was stuck") and tostring(l):sub(1,5)>="15:38" then st=st+1 end end
local o={} for k,v in pairs(b) do o[#o+1]=k.."="..v end print(B.me,os.date("%H:%M:%S"),"free",tostring((select(2,T.freeStations()))),"waxing",LP:GetAttribute("WaxingCount"),"stack",T.fill.best,"stuck since 15:38",st,"bought",table.concat(o," "),"| money",string.format("%.3g",LP.MoneyValue.Value),"mode",tostring(T.mode):sub(1,70))
