--id:1796900434549
--to:FlamedYou2,o_oFlame3
local ok, st = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(st) == "table" and (st.data or st) or {}
local function ser(t, dep) if type(t) ~= "table" then return tostring(t) end if dep > 3 then return "{..}" end local o = {} for k, v in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. ser(v, dep + 1) end return "{" .. table.concat(o, ",") .. "}" end
local keys = {} for k in pairs(d) do keys[#keys + 1] = k end
print(B.me, "keys", table.concat(keys, ","), "| asks", ser(d.asks, 0):sub(1, 900), "| bar", ser(d.bar, 0):sub(1, 400), "| points", tostring(d.points), "| goal", ser(d.goal, 0):sub(1, 200))
