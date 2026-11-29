--id:1795962191193
--to:all
local SAB = getgenv().SAB
local function br(p)
  local r = {}
  for _, c in ipairs(p:GetChildren()) do local n = #c:GetDescendants() if n > 200 then r[#r + 1] = c.Name .. "=" .. n end end
  return table.concat(r, ",")
end
local out = {}
for _, p in ipairs(workspace.Plots:GetChildren()) do
  if p ~= SAB.S.plot then
    local ss = p:FindFirstChild("SquishyStack")
    local e = ss and ss:GetChildren()[1]
    local kids = {}
    if e then for _, c in ipairs(e:GetChildren()) do kids[#kids + 1] = c.Name .. ":" .. #c:GetDescendants() end end
    out[#out + 1] = p.Name .. "{" .. br(p) .. " | entry: " .. table.concat(kids, ",") .. "}"
    if #out >= 2 then break end
  end
end
print(B.me, table.concat(out, " "):sub(1, 900))
