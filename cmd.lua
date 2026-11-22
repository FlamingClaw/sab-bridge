--id:1795369404483
for _, e in ipairs(getgenv().VPHELD or {}) do pcall(function() e[1].Parent = e[2] end) end
getgenv().VPHELD = nil
local st = game:GetService("Stats")
local m = st:FindFirstChild("PerformanceStats") and st.PerformanceStats:FindFirstChild("Memory")
local out = {}
local function walk(o, d)
    for _, c in ipairs(o:GetChildren()) do
        local v = 0
        pcall(function() v = c:GetValue() end)
        if v >= 8 then out[#out + 1] = string.rep("  ", d) .. c.Name .. " = " .. math.floor(v) end
        if d < 2 and v >= 20 then walk(c, d + 1) end
    end
end
if m then walk(m, 0) end
print(table.concat(out, "\n"))
