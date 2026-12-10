--id:1796944657247
--to:FlamedYou2
local R = game.ReplicatedStorage.Remotes.ClanRequest
local function st() local ok, s = pcall(function() return R:InvokeServer("state") end) local d = ok and (s.data or s) or {} return d.points, d.bank and d.bank.bank end
local p0, b0 = st()
local ok, v = pcall(function() return R:InvokeServer("bankDonate", "custom", 50) end)
local function ser(t) if type(t) ~= "table" then return tostring(t) end local o = {} for k, x in pairs(t) do o[#o+1] = tostring(k) .. "=" .. tostring(x) end return "{" .. table.concat(o, ",") .. "}" end
task.wait(1)
local p1, b1 = st()
print(B.me, "points", p0, "->", p1, "bank", b0, "->", b1, "| res", ok, ser(v))
