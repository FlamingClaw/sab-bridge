--id:1795717091561
--to:Lightning_God121
local LP = game:GetService("Players").LocalPlayer
local n = 0
for _, root in ipairs({ LP.PlayerScripts, LP.PlayerGui, game:GetService("ReplicatedStorage") }) do
  for _, s in ipairs(root:GetDescendants()) do
    if s:IsA("LocalScript") or s:IsA("ModuleScript") then
      local ok, c = pcall(decompile, s)
      c = ok and tostring(c) or ""
      if c:find("ThanksgivingAction") or c:find("PecanPie") or s.Name:find("Thanksgiving") or s.Name:find("Season") then
        n = n + 1
        B.post("t_" .. s.Name .. "_" .. n, s:GetFullName() .. "\n" .. c)
      end
    end
  end
end
print("posted", n)
