--id:1798894232691
--to:all
local T=getgenv().SAB_TEAM
if T.role=="main" then
 for _,n in ipairs(T.ACCOUNTS) do local ok,b=pcall(readfile,"SAB/team_reopened_"..n..".txt") print(n,ok and tostring(b):gsub("\n"," ") or "-") end
 for _,n in ipairs({"helper","look"}) do local ok,b=pcall(readfile,"SAB/closer/"..n..".txt") print(n..":\n"..tostring(b)) end
 local ok,b=pcall(readfile,"SAB/closer/log.txt") print("LOGTAIL\n"..tostring(b):sub(-7000))
 local ok,l=pcall(listfiles,"SAB/closer") for _,f in ipairs(l) do local o,c=pcall(readfile,f) print(f:match("[^/\\]+$"),#tostring(c),tostring(c):sub(1,110):gsub("\n"," ")) end
end
print(B.me,"LOG n",#T.log,"first",tostring(T.log[1]):sub(1,120))
for _,l in ipairs(T.log) do local x=l:lower() if x:find("reopen") or x:find("error") or x:find("frozen") or x:find("rejoin") or x:find("health") then print("  ",l:sub(1,220)) end end
