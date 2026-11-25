--id:1795649054345
--to:o_oFlame3
local T = getgenv().SAB_TEAM
pcall(T.paint)
local U = getgenv().SAB.U
local out = {}
for _, d in ipairs(U.alt:GetDescendants()) do
  if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
    local vis = true local p = d while p and p ~= U.alt do if p:IsA("GuiObject") and not p.Visible then vis = false break end p = p.Parent end
    if vis then out[#out+1] = d.Text end
  end
end
print(table.concat(out, "\n"))
