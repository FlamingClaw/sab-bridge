--id:1798205711348
--to:o_oFlame3,FlamedYou2
local TM=getgenv().SAB.TM local a=getgenv().GT0 local g=0 pcall(function() g=TM.glazeCount() end)
print(B.me,os.date("%H:%M"),"finished since",TM.doneN-(a and a.done or 0),"glazed since",tostring((TM.glazed or 0)-(a and a.g or 0)),"in stack",tostring(g),TM.msg,"$/s",game.Players.LocalPlayer:GetAttribute("IncomePerSecond"))
for _,e in ipairs(getgenv().SAB.logAll or {}) do local t=(type(e)=="table" and (e.t or "") or tostring(e)) if t:find("wax done") then print("   ",t:sub(1,130)) end end
