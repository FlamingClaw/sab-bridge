--id:1795408326500
local B = ...
local ph = game.Players.LocalPlayer.PlayerScripts.LocalScript.PetHandler
local names = {}
for _, m in ipairs(ph:GetChildren()) do names[#names + 1] = m.Name .. ":" .. m.ClassName end
print("PetHandler children: " .. table.concat(names, " "))
for _, nm in ipairs({ "Walker", "Home", "Keeper", "Follow", "Plot", "Pets" }) do
    local m = ph:FindFirstChild(nm)
    if m then local ok, src = pcall(decompile, m) B.post("ph_" .. nm, ok and src or "fail") end
end
local ok, src = pcall(decompile, ph) B.post("ph_ROOT", ok and src or "fail")
local pm = workspace:FindFirstChild("PetModels")
local by = {}
for _, m in ipairs(pm and pm:GetChildren() or {}) do by[m.Name] = (by[m.Name] or 0) + 1 end
local L = {} for k, n in pairs(by) do L[#L + 1] = k .. "=" .. n end table.sort(L)
print("PetModels children " .. (pm and #pm:GetChildren() or -1) .. ": " .. table.concat(L, " "))
local ex = pm and pm:GetChildren()[1]
if ex then local a = {} for k, v in pairs(ex:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end print("one model:", ex.Name, ex:GetPivot().Position, table.concat(a, " ")) end
local sp = game:GetService("ReplicatedStorage").PetMeadowSpawns
print("pen spawns now", #sp:GetChildren())
