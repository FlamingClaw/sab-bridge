--id:1795365934268
local mt = getrawmetatable(game)
local out = {}
local function hooked(f) local ok, v = pcall(function() return (isfunctionhooked or is_function_hooked)(f) end) return ok and tostring(v) or "?" end
out[#out + 1] = "namecall hooked " .. hooked(mt.__namecall) .. " | newindex hooked " .. hooked(mt.__newindex) .. " | index hooked " .. hooked(mt.__index)
local p = Instance.new("Part")
local t0 = os.clock()
for i = 1, 20000 do p:GetAttribute("x") end
local t1 = os.clock()
for i = 1, 20000 do p.Transparency = 0.5 end
local t2 = os.clock()
for i = 1, 20000 do local _ = p.Transparency end
local t3 = os.clock()
out[#out + 1] = ("per call: namecall %.2f us | newindex %.2f us | index %.2f us"):format((t1 - t0) / 20000 * 1e6, (t2 - t1) / 20000 * 1e6, (t3 - t2) / 20000 * 1e6)
p:Destroy()
print(table.concat(out, "\n"))
