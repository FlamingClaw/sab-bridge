--id:1796148216078
--to:o_oFlame3
local out = {}
for _, d in ipairs(workspace.Plots:GetDescendants()) do
  if d.Name:find("Pecan") then out[#out + 1] = d:GetFullName():gsub("Workspace.Plots.", "") .. "(" .. d.ClassName .. ")" end
end
local p = workspace.Plots:GetChildren()[1]
local a = {} for k, v in pairs(p and p:GetAttributes() or {}) do a[#a + 1] = k .. "=" .. tostring(v) end
print(B.me, #out, table.concat(out, ", "):sub(1, 1500), "| plot attrs:", table.concat(a, " "):sub(1, 300))
