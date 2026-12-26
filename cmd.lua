--id:1798321014470
--to:o_oFlame3,FlamedYou2
local LP=game.Players.LocalPlayer local a={} for k,v in pairs(LP:GetAttributes()) do if k:find("Guild") or k:find("Wax") or k:find("Roll") then a[#a+1]=k.."="..tostring(v):sub(1,60):gsub("\n",";") end end table.sort(a) print(B.me,table.concat(a," "):sub(1,1100))
