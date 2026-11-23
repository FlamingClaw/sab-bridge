--id:1795401757770
local B = ...
local RS = game:GetService("ReplicatedStorage")
local plr = game.Players.LocalPlayer
local out = {}
local function p(s) out[#out + 1] = s end
-- player attributes
local a = {} for k, v in pairs(plr:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v):sub(1, 60) end table.sort(a)
p("== player attributes (" .. #a .. ")") for _, l in ipairs(a) do p("  " .. l) end
-- modules mentioning passes
p("== modules")
for _, m in ipairs(RS:GetDescendants()) do
    if m:IsA("ModuleScript") then
        local n = m.Name:lower()
        if n:find("pass") or n:find("product") or n:find("pet") or n:find("fuse") or n:find("huge") or n:find("shop") or n:find("robux") or n:find("perk") then p("  " .. m:GetFullName()) end
    end
end
-- PetInfo top-level keys
local ok, I = pcall(function() return require(RS.Modules.PetInfo) end)
if ok and type(I) == "table" then
    local ks = {} for k, v in pairs(I) do ks[#ks + 1] = k .. ":" .. type(v) end table.sort(ks)
    p("== PetInfo keys: " .. table.concat(ks, " "))
    local function dump(t, d, pre)
        if d > 3 then return end
        local keys = {} for k in pairs(t) do keys[#keys + 1] = k end
        table.sort(keys, function(x, y) return tostring(x) < tostring(y) end)
        for _, k in ipairs(keys) do
            local v = t[k]
            if type(v) == "table" then p(pre .. tostring(k) .. " = {") dump(v, d + 1, pre .. "  ") p(pre .. "}")
            else p(pre .. tostring(k) .. " = " .. tostring(v)) end
        end
    end
    for _, k in ipairs({ "Variants", "HugeRecipe", "Caps", "Fuse", "FuseNeed", "Recipes", "Rarities", "Inventory", "Slots", "MaxPets", "Teams" }) do
        if I[k] ~= nil then p("-- " .. k) if type(I[k]) == "table" then dump(I[k], 0, "  ") else p("  " .. tostring(I[k])) end end
    end
end
B.post("passinfo", table.concat(out, "\n"))
print(#out)
