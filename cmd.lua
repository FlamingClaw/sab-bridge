--id:1795402003451
local B = ...
local hits = {}
for _, root in ipairs({ game.Players.LocalPlayer.PlayerScripts, game:GetService("ReplicatedStorage") }) do
    for _, s in ipairs(root:GetDescendants()) do
        if s:IsA("ModuleScript") or s:IsA("LocalScript") then
            local ok, b = pcall(getscriptbytecode, s)
            if ok and type(b) == "string" and b:find("PetRequest", 1, true) then hits[#hits + 1] = s end
        end
    end
end
local names = {}
for _, s in ipairs(hits) do
    names[#names + 1] = s:GetFullName()
    local ok, src = pcall(decompile, s)
    B.post("pr_" .. s.Name, ok and src or "fail")
end
B.post("pr_list", table.concat(names, "\n"))
print(table.concat(names, "\n"))
