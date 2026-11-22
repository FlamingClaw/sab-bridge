--id:1795365296135
local B = ...
local ce = game:GetService("ReplicatedStorage").Packages:FindFirstChild("ClientEffects")
local names = {}
for _, m in ipairs(ce:GetDescendants()) do
    if m:IsA("ModuleScript") then
        names[#names + 1] = m:GetFullName()
        local ok, src = pcall(decompile, m)
        B.post("ce_" .. m.Name, ok and src or "fail")
    end
end
local ok, src = pcall(decompile, ce) B.post("ce_ROOT", ok and src or "fail")
-- who requires ClientEffects
local users = {}
for _, s in ipairs(game.Players.LocalPlayer.PlayerScripts:GetDescendants()) do
    if s:IsA("ModuleScript") or s:IsA("LocalScript") then
        local ok2, b = pcall(getscriptbytecode, s)
        if ok2 and type(b) == "string" and (b:find("ClientEffects", 1, true) or b:find("Fireworks", 1, true)) then users[#users + 1] = s:GetFullName() end
    end
end
B.post("ce_list", table.concat(names, "\n") .. "\nUSERS:\n" .. table.concat(users, "\n"))
print("ok", #names, #users)
