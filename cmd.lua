--id:1795402099886
local B = ...
local p = game.Players.LocalPlayer.PlayerScripts.LocalScript.PetHandler.Panel
local names = {}
for _, m in ipairs(p:GetDescendants()) do
    if m:IsA("ModuleScript") then
        names[#names + 1] = m.Name
        local ok, src = pcall(decompile, m)
        B.post("pp_" .. m.Name, ok and src or "fail")
    end
end
print(table.concat(names, " "))
