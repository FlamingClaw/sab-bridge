--id:1798319982879
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local ok,s=pcall(readfile,"SAB/stats/"..B.me..".csv") local L=s:split("\n") print(B.me,"HEADER",L[1]) for i=2,#L do local t=tonumber(L[i]:match("^(%d+)")) if t and t>1798281600 then print(B.me,os.date("%H:%M",t),L[i]) end end
