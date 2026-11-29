--id:1795960044857
--to:FlamedYou2
local rows = {}
for _, c in ipairs(workspace:GetChildren()) do
  local n = #c:GetDescendants()
  if n > 500 then
    local sub = {}
    for _, s in ipairs(c:GetChildren()) do local m = #s:GetDescendants() if m > 1500 then sub[#sub + 1] = s.Name .. "=" .. m end end
    rows[#rows + 1] = { n = n, t = c.Name .. "(" .. c.ClassName .. ")=" .. n .. (#sub > 0 and (" [" .. table.concat(sub, ","):sub(1, 300) .. "]") or "") }
  end
end
table.sort(rows, function(a, b) return a.n > b.n end)
local out = {} for i = 1, math.min(8, #rows) do out[#out + 1] = rows[i].t end
print(B.me, "total", #workspace:GetDescendants(), "|", table.concat(out, " | "))
