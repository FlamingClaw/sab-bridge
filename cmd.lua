--id:1796947910927
--to:FlamedYou2
local ES = game.ReplicatedStorage.Remotes.EditStack
local CR = game.ReplicatedStorage.Remotes.ClanRequest
local function st() local ok, v = pcall(function() return ES:InvokeServer("State", nil) end) return ok and v and v.state or {} end
local function q() local ok, s = pcall(function() return CR:InvokeServer("state") end) local d = ok and (s.data or s) or {} for _, x in ipairs((d.tasks or {}).list or {}) do if x.kind == "stack" then return x.progress .. "/" .. x.goal end end end
local s0 = st()
local inc0 = s0.incomePerSecond
local idx
for i = #s0.entries, 1, -1 do local e = s0.entries[i] if e.name == "FunnelCakeButter" and (e.glaze or "") == "" then idx = i break end end
local q0 = q()
local ok1, r1 = pcall(function() return ES:InvokeServer("Store", { index = idx, name = "FunnelCakeButter", glaze = "" }) end)
task.wait(1)
local s1 = st()
local sidx
for _, e in ipairs(s1.stored or {}) do if e.name == "FunnelCakeButter" and (e.glaze or "") == "" and not e.unwaxed then sidx = e.index end end
local ok2, r2 = pcall(function() return ES:InvokeServer("Place", { index = sidx, name = "FunnelCakeButter", glaze = "", unwaxed = false, amount = 1 }) end)
task.wait(1.5)
local s2 = st()
local function ser(t) if type(t) ~= "table" then return tostring(t) end local o = {} for k, v in pairs(t) do o[#o+1] = k .. "=" .. tostring(v):sub(1, 40) end return "{" .. table.concat(o, ",") .. "}" end
print(B.me, "store idx", idx, ser(r1), "| entries", #s0.entries, "->", #s1.entries, "->", #s2.entries, "| place sidx", sidx, ser(r2), "| quest", q0, "->", q(), ("| inc %.4g -> %.4g"):format(inc0, s2.incomePerSecond))
