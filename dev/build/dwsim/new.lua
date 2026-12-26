return function() local f=io.open("/home/claude/work/team.lua") local src=f:read("*a") f:close()
local function grab(name) local a=src:find("\nfunction T%."..name.."%(") local b=src:find("\nend",a) return src:sub(a+1,b+4) end
local o={} for l in src:gmatch("[^\n]+") do if l:match("^T%.DW_%u+") and not l:match("TIERS") and not l:match("SLOWEST") then o[#o+1]=l end end
local c=table.concat(o,"\n").."\n"..grab"derbyWaxSample".."\n"..grab"derbyWaxNeed".."\n"..grab"derbyWaxPlan".."\n"..grab"derbyWax".."\nT.derbyWaxGuard=T.derbyWaxGuard or function() end"
if os.getenv("NF") then c=c:gsub("G%.SAB_TEAM_DERBYFIRST == false","true") end return c end
