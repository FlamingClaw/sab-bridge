--id:1795367443829
local out, cnt = {}, 0
local plots = workspace.Plots
local old
old = hookmetamethod(game, "__newindex", newcclosure(function(self, k, v)
    if cnt < 3 and k == "Parent" and typeof(v) == "Instance" and not checkcaller() and v:IsDescendantOf(plots) then
        local ok, nm = pcall(function() return self.Name end)
        if ok and (nm == "Mesh" or nm == "Toppings") then
            cnt = cnt + 1
            out[#out + 1] = nm .. " -> " .. v:GetFullName() .. "\n" .. debug.traceback("", 2)
        end
    end
    return old(self, k, v)
end))
local by = {}
local c = workspace.DescendantAdded:Connect(function(d)
    local path, p = {}, d
    while p and p.Parent and p.Parent ~= workspace do table.insert(path, 1, p.Parent.Name) p = p.Parent end
    local k = table.concat(path, "/", 1, math.min(#path, 3))
    by[k] = (by[k] or 0) + 1
end)
task.wait(30)
c:Disconnect()
hookmetamethod(game, "__newindex", old)
pcall(restorefunction, getrawmetatable(game).__newindex)
local A = {} for k, n in pairs(by) do A[#A + 1] = ("%6d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
out[#out + 1] = "== added 30 s" for i = 1, math.min(15, #A) do out[#out + 1] = A[i] end
print(table.concat(out, "\n"))
