--id:1798926609562
--to:Trashgame6o9o,o_oFlame3
local T=getgenv().SAB_TEAM print(B.me,"snowHold",tostring(T.snowHold)) for k,v in pairs(T.snow or {}) do print("  ",k,tostring(v):sub(1,120)) end for _,l in ipairs(T.log) do if tostring(l):lower():find("snow") then print("   L",l:sub(1,150)) end end
