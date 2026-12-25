--id:1798203261435
--to:o_oFlame3,Lightning_God121,PINKYSAYSG,Trashgame6o9o,trashgame6o9
local G=getgenv() local T=G.SAB_TEAM for _,l in ipairs(T.log) do if l:find("LIMITED") or l:find("GIFT") then print("  T",l:sub(1,160)) end end
for _,e in ipairs(G.SAB.logAll or {}) do local t=(type(e)=="table" and (e.t or "") or tostring(e)) if t:find("ChristmasTree") or t:find("Christmas Tree") or t:find("GIFT") then print("  C",t:sub(1,140)) end end print(B.me)
