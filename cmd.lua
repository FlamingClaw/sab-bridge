--id:1795367288822
local seen = setmetatable({}, { __mode = "k" })
local stats = { new = 0, again = 0 }
local names = {}
local stack4 = workspace.Plots["4"]:FindFirstChild("SquishyStack")
local st6 = workspace.Plots["6"]:FindFirstChild("WaxStations")
local lb = workspace.Leaderboards
local tr = {}
local function watch(root, tag)
    return root.DescendantAdded:Connect(function(d)
        if seen[d] then stats[tag .. " again"] = (stats[tag .. " again"] or 0) + 1 else seen[d] = true stats[tag .. " new"] = (stats[tag .. " new"] or 0) + 1 end
        local k = tag .. " " .. d.ClassName .. " " .. d.Name .. " <" .. (d.Parent and d.Parent.Name or "?")
        names[k] = (names[k] or 0) + 1
        if #tr < 2 and tag == "stack4" and not seen.tr then
            seen.tr = true
            local ok = pcall(function() tr[#tr + 1] = "trace: " .. tostring(getcallingscript and getcallingscript()) end)
        end
    end)
end
local cs = { watch(stack4, "stack4"), watch(st6, "st6"), watch(lb, "board") }
local rem = 0
local r = stack4.DescendantRemoving:Connect(function() rem = rem + 1 end)
task.wait(40)
for _, c in ipairs(cs) do c:Disconnect() end r:Disconnect()
local out = {}
for k, v in pairs(stats) do out[#out + 1] = k .. "=" .. v end
out[#out + 1] = "stack4 removed " .. rem
local A = {} for k, n in pairs(names) do A[#A + 1] = ("%5d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
for i = 1, math.min(20, #A) do out[#out + 1] = A[i] end
print(table.concat(out, "\n"))
