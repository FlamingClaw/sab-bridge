--id:1795720338293
--to:Lightning_God121
local LP = game:GetService("Players").LocalPlayer
local acts, n = {}, 0
for _, root in ipairs({ LP.PlayerScripts, LP.PlayerGui, game:GetService("ReplicatedStorage") }) do
  for _, s in ipairs(root:GetDescendants()) do
    if s:IsA("LocalScript") or s:IsA("ModuleScript") then
      local ok, c = pcall(decompile, s)
      c = ok and tostring(c) or ""
      if c:find("PetRequest") then
        n = n + 1
        for line in c:gmatch("[^\n]+") do
          if line:find("PetRequest") or line:find('request%("') or line:find('call%("') or line:find('[Ss]ell') then acts[#acts + 1] = s.Name .. ": " .. line:gsub("^%s+", ""):sub(1, 160) end
        end
        if s.Name:find("Pet") then B.post("p_" .. s.Name .. "_" .. n, s:GetFullName() .. "\n" .. c) end
      end
    end
  end
end
print("scripts", n)
print(table.concat(acts, "\n"))
