--id:1797299565844
--to:o_oFlame3
local R = game.ReplicatedStorage.Remotes.ClanRequest
local ok, r = pcall(function() return R:InvokeServer("best") end)
local rows = r.data.rows
local o = {}
for i, row in ipairs(rows) do if i <= 3 or i >= 14 then local k = {} for a, v in pairs(row) do k[#k+1] = a .. "=" .. tostring(v):sub(1, 30) end o[#o+1] = i .. ": " .. table.concat(k, " ") end end
print(B.me, "#rows", #rows, "mine", r.data.mine, "\n" .. table.concat(o, "\n"))
