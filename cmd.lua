--id:1795713549574
--to:FlamedYou2
local LP = game:GetService("Players").LocalPlayer
local n = 0
for _, root in ipairs({ LP.PlayerScripts, LP.PlayerGui, game:GetService("ReplicatedStorage") }) do
  for _, s in ipairs(root:GetDescendants()) do
    if s:IsA("LocalScript") or s:IsA("ModuleScript") then
      local ok, c = pcall(decompile, s)
      c = ok and tostring(c) or ""
      if c:find("FinishWax") or c:find("[Ff]reeFinish") or c:find('"finish"') then
        n = n + 1
        B.post("f_" .. s.Name .. "_" .. n, s:GetFullName() .. "\n" .. c)
      end
    end
  end
end
print("posted", n)
