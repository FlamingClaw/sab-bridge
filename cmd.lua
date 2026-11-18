--id:1794960298659
local B = ...
local RS = game:GetService("ReplicatedStorage")
local names = {}
for _, m in ipairs(RS.Modules:GetChildren()) do
  if m:IsA("ModuleScript") then
    local ok, v = pcall(require, m)
    local s = ok and B.ser(v, 10, 2000) or ("REQUIRE ERROR: " .. tostring(v))
    local okd, src = pcall(decompile, m)
    B.post("mod_" .. m.Name, "-- DATA\n" .. s .. "\n\n-- DECOMPILED\n" .. (okd and tostring(src) or ("decompile failed: " .. tostring(src))))
    names[#names+1] = m.Name .. " " .. (ok and "ok" or "ERR") .. " " .. #s
  end
end
-- local scripts of the game
local LP = game.Players.LocalPlayer
local ls = {}
for _, root in ipairs({LP:FindFirstChild("PlayerScripts"), LP:FindFirstChild("PlayerGui"), LP.Character, game:GetService("StarterPlayer"), RS}) do
  if root then
    for _, d in ipairs(root:GetDescendants()) do
      if (d:IsA("LocalScript") or (d:IsA("ModuleScript") and not d:IsDescendantOf(RS.Modules))) and not d:IsDescendantOf(RS.Packages) then
        ls[#ls+1] = d:GetFullName() .. " [" .. d.ClassName .. "]"
      end
    end
  end
end
print(table.concat(names, "\n"))
print("== client scripts (" .. #ls .. ")")
print(table.concat(ls, "\n"))
