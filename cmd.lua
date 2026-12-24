--id:1798115291333
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local T=getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
local o={} for k,v in pairs(LP:GetAttributes()) do local s=tostring(k) if s:find("Boost") or s:find("Perk") or s:find("Camp") or s:find("Wax") or s:find("Dice") or s:find("Present") or s:find("Daily") then o[#o+1]=s.."="..tostring(v) end end table.sort(o)
print(B.me,"now",math.floor(workspace:GetServerTimeNow()),"derbyEnds",tostring(T.clan.derbyEnds),"localtime",os.date("%H:%M"),table.concat(o," "))
