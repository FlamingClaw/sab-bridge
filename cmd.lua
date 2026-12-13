--id:1797150869922
--to:autofarmcash0,YourSeniorPapi,o_oFlame3
local St = game:GetService("Stats")
local r = {}
for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
  local ok, v = pcall(function() return St:GetMemoryUsageMbForTag(t) end)
  if ok and v and v >= 8 then r[#r+1] = { t.Name, math.floor(v) } end
end
table.sort(r, function(a, b) return a[2] > b[2] end)
local o = {} for _, x in ipairs(r) do o[#o+1] = x[1] .. "=" .. x[2] end
local pl = {}
for _, q in ipairs(workspace.Plots:GetChildren()) do
  for _, c in ipairs(q:GetChildren()) do
    local n = 0 for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then n = n + 1 end end
    if n > 40 and q ~= getgenv().SAB.S.plot then pl[#pl+1] = q.Name .. "." .. c.Name .. "=" .. n end
  end
end
local inst = #game:GetDescendants()
print(B.me, "TOTAL", math.floor(St:GetTotalMemoryUsageMb()), "inst", inst, "|", table.concat(o, " "), "| other plots:", table.concat(pl, " "))
