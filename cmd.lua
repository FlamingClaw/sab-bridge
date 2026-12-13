--id:1797150853472
--to:autofarmcash0
local SAB = getgenv().SAB
local P = SAB.S.plot
local par = P and P.Parent
local o = {}
o[#o+1] = "plot " .. (P and P:GetFullName() or "nil") .. " parent kids " .. (par and #par:GetChildren() or 0)
local tot = 0 for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then tot = tot + 1 end end
o[#o+1] = "ws parts " .. tot
-- per child of my plot: basepart count
local rows = {}
for _, c in ipairs(P and P:GetChildren() or {}) do
  local n = 0 for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then n = n + 1 end end
  rows[#rows+1] = { c.Name .. "(" .. c.ClassName .. ")", n }
end
table.sort(rows, function(a, b) return a[2] > b[2] end)
for i = 1, math.min(12, #rows) do o[#o+1] = rows[i][1] .. "=" .. rows[i][2] end
-- other plots totals
for _, q in ipairs(par and par:GetChildren() or {}) do
  local n = 0 for _, d in ipairs(q:GetDescendants()) do if d:IsA("BasePart") then n = n + 1 end end
  o[#o+1] = q.Name .. ":" .. tostring(q:GetAttribute("Owner") or q:GetAttribute("OwnerId") or "") .. "=" .. n
end
print(B.me, "MEM", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()), table.concat(o, " | "))
