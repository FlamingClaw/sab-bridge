--id:1798286646895
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM local n=0 for _,l in ipairs(T.log) do if tostring(l):find("pad was stuck") or tostring(l):find("rror") then n=n+1 print(B.me,"v"..T.version,tostring(l):sub(1,130)) end end print(B.me,"v"..T.version,"total",n,"since",tostring(T.log[1]):sub(1,8))
