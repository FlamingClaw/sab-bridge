--id:1795368713732
local B = ...
local pg = game.Players.LocalPlayer.PlayerGui
local function snap()
    local t = {}
    for _, g in ipairs(pg:GetChildren()) do
        for _, f in ipairs(g:GetChildren()) do
            local n = 0 for _ in ipairs(f:GetDescendants()) do n = n + 1 end
            t[g.Name .. "/" .. f.Name] = (t[g.Name .. "/" .. f.Name] or 0) + n + 1
        end
    end
    return t
end
local a = snap()
local added = {}
local c = pg.DescendantAdded:Connect(function(d)
    local p, path = d, {}
    while p and p.Parent and p.Parent ~= pg do table.insert(path, 1, p.Parent.Name) p = p.Parent end
    local k = table.concat(path, "/", 1, math.min(#path, 4)) .. " :" .. d.ClassName
    added[k] = (added[k] or 0) + 1
end)
task.wait(60)
c:Disconnect()
local b = snap()
local out = {}
local L = {}
for k, n in pairs(b) do L[#L + 1] = { k, n, n - (a[k] or 0) } end
table.sort(L, function(x, y) return x[2] > y[2] end)
out[#out + 1] = "== biggest UI parts (now, change in 60 s)"
for i = 1, math.min(15, #L) do out[#out + 1] = ("%6d %+5d %s"):format(L[i][2], L[i][3], L[i][1]) end
local A = {} for k, n in pairs(added) do A[#A + 1] = ("%5d %s"):format(n, k) end table.sort(A, function(x, y) return x > y end)
out[#out + 1] = "== added in 60 s" for i = 1, math.min(20, #A) do out[#out + 1] = A[i] end
B.post("gui", table.concat(out, "\n"))
print(table.concat(out, "\n"))
