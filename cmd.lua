--id:1796952944319
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local tr = T.tr or {}
local f = {} for k, v in pairs(tr) do if type(v) ~= "table" and type(v) ~= "function" then f[#f+1] = k .. "=" .. tostring(v) end end
print(B.me, "tr:", table.concat(f, ","))
local n, L = #T.log, {}
for i = math.max(1, n - 25), n do L[#L+1] = tostring(T.log[i]):sub(1, 150) end
print(table.concat(L, "\n"))
local cnt, pets = 0, {}
for _, s in ipairs(T.peers()) do pets[#pets+1] = tostring(s.name) .. " want=" .. tostring(s.want):sub(1, 80) .. " goal=" .. tostring(s.goal):sub(1,80) .. " free=" .. tostring(s.free) end
print(table.concat(pets, "\n"))
