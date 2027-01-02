--id:1798925851043
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S=getgenv().SAB_TEAM,getgenv().SAB
print("@@TLOG",#T.log) for _,l in ipairs(T.log) do l=type(l)=="table" and (l.text or l[2] or l[1]) or l print("T",tostring(l):gsub("\n"," "):sub(1,230)) end
local L=S.logAll or S.S.logAll or {} print("@@SLOG",#L) for _,l in ipairs(L) do l=type(l)=="table" and (l.text or l[2] or l[1]) or l if not tostring(l):find("TEAM") then print("S",tostring(l):gsub("\n"," "):sub(1,200)) end end
