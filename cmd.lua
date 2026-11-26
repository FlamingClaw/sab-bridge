--id:1795689115077
--to:o_oFlame3
local LP = game:GetService("Players").LocalPlayer
local th = LP.PlayerScripts:FindFirstChild("TradeHandler", true)
local all = {}
for _, m in ipairs(th:GetDescendants()) do
  if m:IsA("ModuleScript") then
    local ok, c = pcall(decompile, m)
    if ok then B.post("tr_" .. m.Name, tostring(c)) all[#all+1] = m.Name end
  end
end
print("modules under TradeHandler:", table.concat(all, ", "))
