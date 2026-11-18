--id:1794960994531
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
local HS = game:GetService("HttpService")
local MS = game.ReplicatedStorage.PetMeadowSpawns
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local meadow = workspace:FindFirstChild("PetMeadow")
print("dist to meadow:", hrp and meadow and meadow:FindFirstChild("SpawnArea") and math.floor((hrp.Position - meadow.SpawnArea.Position).Magnitude))
-- pick a cheap Frog/Hamster not adopted by me
local target
for _, s in ipairs(MS:GetChildren()) do
  local p = s:GetAttribute("Pet")
  if (p == "Frog" or p == "Hamster" or p == "Chicken") and not s:GetAttribute("A_" .. LP.UserId) then target = s break end
end
if not target then print("no cheap pet in pen right now:") for _, s in ipairs(MS:GetChildren()) do print(" ", s.Name, s:GetAttribute("Pet"), s:GetAttribute("Variant")) end return end
local before = {} for _, p in ipairs(HS:JSONDecode(LP:GetAttribute("PetsData")).pets) do before[p.id] = true end
print("trying remote adopt of", target.Name, target:GetAttribute("Pet"))
local ok, r = pcall(function() return R.PetRequest:InvokeServer("adopt", target.Name) end)
print("adopt ->", ok, B.ser(r, 3))
task.wait(1.5)
local newId
for _, p in ipairs(HS:JSONDecode(LP:GetAttribute("PetsData")).pets) do if not before[p.id] then newId = p.id print("new pet:", B.ser(p, 2)) end end
if newId then
  local ok2, r2 = pcall(function() return R.PetRequest:InvokeServer("sell", newId) end)
  print("sold it back ->", ok2, B.ser(r2, 3))
end
