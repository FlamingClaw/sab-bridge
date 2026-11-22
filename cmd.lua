--id:1795369292866
local add, rem = {}, {}
local function key(d)
    local path, p = {}, d
    while p and p.Parent and p.Parent ~= workspace do table.insert(path, 1, p.Parent.Name) p = p.Parent end
    return table.concat(path, "/", 1, math.min(#path, 2))
end
local c1 = workspace.DescendantAdded:Connect(function(d) local k = key(d) add[k] = (add[k] or 0) + 1 end)
local c2 = workspace.DescendantRemoving:Connect(function(d) local k = key(d) rem[k] = (rem[k] or 0) + 1 end)
local pos = {}
for i = 1, 30 do task.wait(1) local c = game.Players.LocalPlayer.Character local p = c and c:GetPivot().Position if p then pos[#pos + 1] = ("%.0f,%.0f,%.0f"):format(p.X, p.Y, p.Z) end end
c1:Disconnect() c2:Disconnect()
local all = {}
for k, n in pairs(add) do all[k] = { n, rem[k] or 0 } end
for k, n in pairs(rem) do if not all[k] then all[k] = { 0, n } end end
local L = {} for k, v in pairs(all) do L[#L + 1] = { k, v[1], v[2] } end table.sort(L, function(a, b) return a[2] + a[3] > b[2] + b[3] end)
local out = { "pos: " .. table.concat(pos, " ") }
for i = 1, math.min(20, #L) do out[#out + 1] = ("+%6d -%6d %s"):format(L[i][2], L[i][3], L[i][1]) end
print(table.concat(out, "\n"))
