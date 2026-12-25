--id:1798230983765
--to:PINKYSAYSG,o_oFlame3
local T=getgenv().SAB_TEAM local ok,s=pcall(readfile,"SAB/stats/"..B.me..".csv") for l in s:gmatch("[^\n]+") do local t=tonumber(l:match("^(%d+)")) if t and t>1798215000 and t<1798220700 then print(B.me,os.date("%H:%M",t),l) end end
for _,l in ipairs(T.log) do local h=tostring(l):sub(1,5) if h>="10:20" and h<="11:20" then print("  ",tostring(l):sub(1,170)) end end
