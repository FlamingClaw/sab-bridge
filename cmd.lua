--id:1798207867742
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer print(B.me,"v"..T.version,"leak cleaned: scopes",T.pf.scopes,"troves",T.pf.troves,("%.1f ms"):format(T.pf.ms),"popups off",tostring(T.pf.off),"snd",tostring(T.strip.freed),"heap",math.floor(gcinfo()/1024),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"pulls",T.dp.pulls,"glazed",getgenv().SAB.TM.glazed.."/"..getgenv().SAB.TM.doneN)
for _,l in ipairs(T.log) do if l:lower():find("error") then print("   ERR",l:sub(1,170)) end end
