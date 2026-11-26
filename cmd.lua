--id:1795724057466
--to:FlamedYou2
local LP = game:GetService("Players").LocalPlayer
local n = 0
for _, root in ipairs({ LP.PlayerScripts, LP.PlayerGui, game:GetService("ReplicatedStorage") }) do
  for _, s in ipairs(root:GetDescendants()) do
    if s:IsA("LocalScript") or s:IsA("ModuleScript") then
      local ok, c = pcall(decompile, s)
      c = ok and tostring(c) or ""
      if c:find("RollConfirm") then
        n = n + 1
        B.post("r_" .. s.Name .. "_" .. n, s:GetFullName() .. "\n" .. c)
        for line in c:gmatch("[^\n]+") do if line:find("RollConfirm") or line:find("FireServer") or line:find("InvokeServer") then print(s.Name, line:gsub("^%s+", ""):sub(1, 170)) end end
      end
    end
  end
end
print("scripts", n)
for _, r in ipairs(game:GetService("ReplicatedStorage").Remotes:GetChildren()) do if r.Name:find("Roll") then print("remote", r.Name, r.ClassName) end end
