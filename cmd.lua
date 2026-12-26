--id:1798316521327
--to:o_oFlame3,FlamedYou2
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local a={} for k,v in pairs(LP:GetAttributes()) do if (k:find("Boost") or k:find("Potion") or k:find("Until") or k:find("Luck")) and v~=0 and v~="" and v~=false then a[#a+1]=k.."="..tostring(v):sub(1,24) end end table.sort(a) print(B.me,table.concat(a," "):sub(1,700)) print("   first log",tostring(T.log[1]):sub(1,80)) for _,l in ipairs(T.log) do local x=tostring(l) if x:lower():find("potion") or x:lower():find("boost") or x:find("new tier") then print("   ",x:sub(1,150)) end end
