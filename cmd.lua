--id:1795365464008
local B = ...
local added, top = {}, {}
local function anc(d)
    local p, path = d, {}
    for i = 1, 5 do p = p.Parent if not p or p == workspace then break end table.insert(path, 1, p.Name) end
    return table.concat(path, "/")
end
local c = workspace.DescendantAdded:Connect(function(d)
    local k = d.ClassName .. " " .. d.Name
    added[k] = (added[k] or 0) + 1
    -- which top-level model (butter) it arrived in
    local m = d:FindFirstAncestorWhichIsA("Model")
    local mm = m
    while mm and mm.Parent and mm.Parent:IsA("Model") do mm = mm.Parent end
    local tk = mm and (mm.Name .. " @ " .. anc(mm)) or "?"
    top[tk] = (top[tk] or 0) + 1
end)
task.wait(20)
c:Disconnect()
local A = {} for k, n in pairs(added) do A[#A + 1] = ("%5d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
local T = {} for k, n in pairs(top) do T[#T + 1] = ("%5d %s"):format(n, k) end table.sort(T, function(a, b) return a > b end)
local out = { "== by class/name" } for i = 1, math.min(15, #A) do out[#out + 1] = A[i] end
out[#out + 1] = "== by top model / where" for i = 1, math.min(25, #T) do out[#out + 1] = T[i] end
B.post("adds", table.concat(out, "\n"))
print(table.concat(out, "\n"))
