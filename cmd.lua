--id:1797149286252
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local o = {}
for _, l in ipairs(T.log) do if l:find("CAMPFIRE") or l:find("campfire") or l:find("plot") then o[#o+1] = l:sub(1, 140) end end
for i = math.max(1, #o - 12), #o do print(B.me, o[i]) end
print(B.me, "travelAt in", math.floor(T.camp.travelAt - os.clock()))
