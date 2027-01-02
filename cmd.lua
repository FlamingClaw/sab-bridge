--id:1798894351573
--to:all
local T=getgenv().SAB_TEAM
if T.role=="main" then
 local ok,b=pcall(readfile,"SAB/closer/log.txt") b=tostring(b) print("LOG1\n"..b:sub(1,-6900))
 local function ls(d) local ok,l=pcall(listfiles,d) local o={} for _,f in ipairs(ok and l or {}) do o[#o+1]=f:match("[^/\\]+$") end print(d,#o,table.concat(o," "):sub(1,6000)) end
 ls("SAB")
 print("HISTFN",tostring(T.histTick))
end
for _,l in ipairs(T.log) do print("  ",l:sub(1,200)) end
