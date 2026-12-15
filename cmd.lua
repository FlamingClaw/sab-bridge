--id:1797299594464
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local ch = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local s = ch:FindFirstChild("Best", true)
local src = tostring(select(2, pcall(decompile, s)))
local arg = src:match('action = "gw",%s*arg = "([^"]+)"') or src:match('arg = "([^"]+)"')
local R = game.ReplicatedStorage.Remotes.ClanRequest
local ok, r = pcall(function() return R:InvokeServer("gw", arg) end)
local d = ok and type(r) == "table" and r.data or r
local rows = type(d) == "table" and (d.rows or d) or {}
local o = {}
for i, row in ipairs(rows) do if i <= 12 or (type(row) == "table" and row.nm == "KIMCHI JR") then local k = {} for a, v in pairs(row) do if a ~= "em" and a ~= "id" then k[#k+1] = a .. "=" .. tostring(v):sub(1, 24) end end o[#o+1] = i .. ": " .. table.concat(k, " ") end end
local dk = {} if type(d) == "table" then for a, v in pairs(d) do dk[#dk+1] = a .. ":" .. type(v) .. (type(v) ~= "table" and ("=" .. tostring(v)) or "") end end
print(B.me, "arg", tostring(arg), "keys", table.concat(dk, ","), "#rows", #rows, "\n" .. table.concat(o, "\n"))
