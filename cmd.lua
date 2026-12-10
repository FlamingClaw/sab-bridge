--id:1796944570671
--to:autofarmcash0
local p = getgenv().SAB.S.plot
local out = {}
for _, d in ipairs(p:GetDescendants()) do
  if (d:IsA("TextLabel") and d.Text ~= "" and d.Visible) or (d:IsA("ProximityPrompt") and d.Enabled) then
    local path = d:GetFullName():gsub("^.-Plots%.%d+%.", "")
    if path:find("Wax") or path:find("Buy") or path:find("Floor") then
      out[#out+1] = path:sub(-60) .. "=" .. (d:IsA("TextLabel") and d.Text or (d.ActionText .. "/" .. d.ObjectText)):gsub("\n", " "):sub(1, 60)
    end
  end
end
print(B.me, #out, table.concat(out, " ; "):sub(1, 3000))
