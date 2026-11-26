--id:1795720359693
--to:Lightning_God121
local LP = game:GetService("Players").LocalPlayer
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if (s.Name == "Panel" or s.Name == "MultiSell" or s.Name == "Detail") and s:IsA("ModuleScript") and s:GetFullName():find("Pet") then
    local ok, c = pcall(decompile, s)
    if ok then B.post("q_" .. s.Name, s:GetFullName() .. "\n" .. tostring(c)) end
  end
end
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s.Name == "MultiSell" then for _, ch in ipairs(s.Parent:GetChildren()) do print("sibling", ch.Name, ch.ClassName) end break end
end
