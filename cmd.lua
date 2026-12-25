--id:1798204498585
--to:o_oFlame3,FlamedYou2
-- in-memory hot patch (CHURN v42): glaze team stays on 7 s after a station clears (the butter lands on the
-- stack ~3.7 s after, and THAT is when the glaze is rolled). Undo: getgenv().SAB.TM.tick = getgenv().SAB.TM._gt0
local TM=getgenv().SAB.TM local tk=(type(tick)=="function") and tick or os.clock
TM._gt0=TM._gt0 or TM.tick
local o=TM._gt0
TM.tick=function(...)
  local g=TM.glazeFor
  local r=o(...)
  if g and TM.glazeFor~=g then local s=g.st if not(s.Parent and s:GetAttribute("HasSquishy") and s:GetAttribute("PourId")==g.id) then TM.tailTo=tk()+7 end end
  if TM.tailTo and tk()<TM.tailTo then TM.afterUntil=math.max(TM.afterUntil or 0,TM.tailTo) end
  return r
end
print(B.me,"glaze tail on")
getgenv().SAB_GLAZEPLACE=nil local LP=game.Players.LocalPlayer local g,b=0,0 pcall(function() g=TM.glazeCount() end) getgenv().GT0={at=os.time(),done=TM.doneN,g=TM.glazed} print("  waxing",LP:GetAttribute("WaxingCount"),"next",TM.msg,"finished",TM.doneN,"glazed",tostring(TM.glazed),"in stack",tostring(g))
