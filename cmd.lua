--id:1795369993978
local SAB = getgenv().SAB
local tot = {}
for _, pl in ipairs(workspace.Plots:GetChildren()) do
    local row = {}
    for _, c in ipairs(pl:GetChildren()) do
        local n = 0 for _ in ipairs(c:GetDescendants()) do n = n + 1 end
        if n > 200 then row[#row + 1] = c.Name .. "=" .. n end
        tot[c.Name] = (tot[c.Name] or 0) + n
    end
    table.sort(row)
    print("plot " .. pl.Name .. (pl == SAB.S.plot and " (mine)" or "") .. ": " .. table.concat(row, " "))
end
local T = {} for k, n in pairs(tot) do T[#T + 1] = ("%s=%d"):format(k, n) end table.sort(T, function(a, b) return tonumber(a:match("%d+$")) > tonumber(b:match("%d+$")) end)
print("all plots: " .. table.concat(T, " ", 1, math.min(12, #T)))
print("workspace", #workspace:GetDescendants(), "mem", game:GetService("Stats"):GetTotalMemoryUsageMb())
