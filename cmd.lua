--id:1798230705921
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local ok,s=pcall(readfile,"SAB/stats/"..B.me..".csv") if not ok then print(B.me,"no stats") return end
local L=s:split("\n") print(B.me,"lines",#L,"head",L[1]) for i=2,#L do if (i%3==0) or i>#L-2 then print("  ",L[i]) end end
