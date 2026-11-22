--id:1795366596786
local B = ...
local plots = workspace.Plots
local by = {}
local c = workspace.DescendantAdded:Connect(function(d)
    local path, p = {}, d
    while p and p.Parent and p.Parent ~= workspace do table.insert(path, 1, p.Parent.Name) p = p.Parent end
    local k = table.concat(path, "/", 1, math.min(#path, 4))
    by[k] = (by[k] or 0) + 1
end)
task.wait(20)
c:Disconnect()
local A = {} for k, n in pairs(by) do A[#A + 1] = ("%5d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
local out = { "my plot: " .. tostring(getgenv().SAB.S.plot and getgenv().SAB.S.plot.Name) .. " | busy " .. tostring(getgenv().SAB.S.busyText) }
for i = 1, math.min(30, #A) do out[#out + 1] = A[i] end
-- who builds the boards
local lb = workspace:FindFirstChild("Leaderboards")
out[#out + 1] = "Leaderboards: " .. tostring(lb and lb.ClassName)
local cb = workspace:FindFirstChild("ClanBoard")
out[#out + 1] = "ClanBoard: " .. tostring(cb and cb:GetFullName())
local ugc = workspace:FindFirstChild("Ugc")
if ugc then local n = 0 for _ in ipairs(ugc:GetDescendants()) do n = n + 1 end out[#out + 1] = "Ugc descendants " .. n .. " children: " .. #ugc:GetChildren() end
B.post("adds2", table.concat(out, "\n"))
print(table.concat(out, "\n"))
