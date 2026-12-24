--id:1798116528038
--to:o_oFlame3,PINKYSAYSG
local LP=game.Players.LocalPlayer local o={} for k,v in pairs(LP:GetAttributes()) do if k:find("Luck") or k:find("GuildUp") or k:find("Glaze") or k:find("Speed") or k:find("PetIncome") or k:find("Mult") then o[#o+1]=k.."="..tostring(v) end end table.sort(o)
print(B.me,table.concat(o," "))
