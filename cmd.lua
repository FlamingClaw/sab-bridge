--id:1798535188501
--to:Lightning_God121,PINKYSAYSG
local S,T=getgenv().SAB,getgenv().SAB_TEAM local o={} for k,v in pairs(T.fill) do o[#o+1]=k.."="..tostring(v) end print(B.me,table.concat(o," "):sub(1,400))
for _,l in ipairs(T.log) do l=tostring(l) if not l:find("DERBY pull") then print("  ",l:sub(1,185)) end end
