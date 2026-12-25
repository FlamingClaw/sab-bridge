--id:1798203472926
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,LP=G.SAB_TEAM,game.Players.LocalPlayer local h={}
for _,e in ipairs(G.SAB.logAll or {}) do local t=(type(e)=="table" and (e.t or "") or tostring(e)) if (t:find("Limited") or t:find("LIMITED") or t:find("Christmas Tree") or t:find("ChristmasTree") or t:find("Gingerbread House") or t:find("GingerbreadHouse") or t:find("Nutcracker") or t:find("GIFT")) and #h<14 then h[#h+1]=t:sub(1,130) end end
print(B.me,"held",tostring(LP:GetAttribute("SquishyEquipped")),"presents",LP:GetAttribute("PresentsFree"),"gold",LP:GetAttribute("GoldenPulls")) for i=math.max(1,#h-7),#h do print("   ",h[i]) end
