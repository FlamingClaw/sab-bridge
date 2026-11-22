--id:1795365953376
local st = game:GetService("Stats")
local out = {}
local function walk(o, d)
    if d > 3 then return end
    for _, c in ipairs(o:GetChildren()) do
        local v = ""
        pcall(function() v = c:GetValueString() end)
        if v ~= "" or #c:GetChildren() > 0 then out[#out + 1] = string.rep("  ", d) .. c.Name .. " = " .. v end
        walk(c, d + 1)
    end
end
pcall(walk, st, 0)
-- raw CPU speed
local t0 = os.clock() local x = 0 for i = 1, 2e6 do x = x + i % 7 end
out[#out + 1] = ("bench 2e6 loop: %.1f ms"):format((os.clock() - t0) * 1000)
print(table.concat(out, "\n"):sub(1, 6000))
