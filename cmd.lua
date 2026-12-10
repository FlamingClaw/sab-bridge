--id:1796944340186
--to:o_oFlame3
local ok, s = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local function ser(t, dep) if type(t) ~= "table" then return tostring(t) end if dep > 3 then return "{..}" end local o = {} for k, v in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. ser(v, dep + 1) end return "{" .. table.concat(o, ",") .. "}" end
local c = d.clan or {}
local ck = {} for k, v in pairs(c) do if type(v) ~= "table" then ck[#ck+1] = k .. "=" .. tostring(v):sub(1, 30) end end
print(B.me, "bank", ser(d.bank, 0):sub(1, 1500), "| clan", table.concat(ck, " "):sub(1, 800), "| members", ser(c.members, 0):sub(1, 900), "| tasks", ser(d.tasks, 0):sub(1, 900))
