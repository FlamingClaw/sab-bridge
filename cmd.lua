--id:1795962230313
--to:all
local SAB = getgenv().SAB
local best, bn
for _, p in ipairs(workspace.Plots:GetChildren()) do
  local ws = p:FindFirstChild("WaxStations")
  for _, s in ipairs(ws and ws:GetChildren() or {}) do
    local n = #s:GetDescendants()
    if not bn or n > bn then best, bn = s, n end
  end
end
local function tree(o, d, out)
  for _, c in ipairs(o:GetChildren()) do
    local n = #c:GetDescendants()
    if n >= 20 then out[#out + 1] = string.rep(">", d) .. c.Name .. "(" .. c.ClassName .. ")=" .. n if d < 4 then tree(c, d + 1, out) end end
  end
end
local out = {}
tree(best, 1, out)
print(B.me, "biggest station", best and best:GetFullName(), bn, "|", table.concat(out, " "):sub(1, 900))
