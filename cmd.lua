--id:1798321291194
--to:all
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local g=function(k) return tostring(LP:GetAttribute(k)) end
print(B.me,"WrapReady",g("WrapReady"),"fastEnds",g("WrapFastWaxEnds"),"snow",g("WrapSnowDayEnds"),"dice",g("DiceTickets"),"presents",g("PresentsExtras"),"flakes",g("Snowflakes"),"golden",g("GoldenPullsLeft"),g("GoldenPull"),"| wrap",tostring(T.wrap and T.wrap.msg),"| x11",tostring(T.x11 and T.x11.msg),"| bst",tostring(T.bst and T.bst.msg),"| gold",tostring(T.gold and T.gold.msg))
