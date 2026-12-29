--id:1798522662017
--to:o_oFlame3,FlamedYou2
local LP=game.Players.LocalPlayer local T=getgenv().SAB_TEAM
local a={} for k,v in pairs(LP:GetAttributes()) do k=tostring(k) if k:find("Social") or k:find("Head") or k:find("Guild") or k:find("Boost") or k:find("Ends") or k:find("Potion") or k:find("Fast") then a[#a+1]=k.."="..tostring(v):gsub("\n",";"):sub(1,70) end end table.sort(a) print(B.me,workspace:GetServerTimeNow(),table.concat(a," "))
local dd=T.clan.derby print("derby",dd and dd.score, "file",readfile("SAB/team_derbyshare.txt"))
