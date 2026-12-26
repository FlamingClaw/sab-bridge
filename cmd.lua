--id:1798320845202
--to:PINKYSAYSG,o_oFlame3
local T,S=getgenv().SAB_TEAM,getgenv().SAB
print(B.me,"T.log",#T.log) for i,l in ipairs(T.log) do local x=tostring(l) if i<=3 or x:find("FireNoodles") or x:find("could not") then print("  ",x:sub(1,170)) end if i>60 then break end end
