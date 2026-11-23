--id:1795401791377
local B = ...
local RS = game:GetService("ReplicatedStorage")
for _, nm in ipairs({ "PetInfo", "GamepassPerks", "ShopProducts" }) do
    local m = RS.Modules:FindFirstChild(nm)
    local ok, src = pcall(decompile, m)
    B.post("src_" .. nm, ok and src or "fail")
end
local I = require(RS.Modules.PetInfo)
local HS = game:GetService("HttpService")
local function safe(t, d)
    d = d or 0
    if type(t) ~= "table" then return (type(t) == "function") and "<fn>" or t end
    if d > 6 then return "<deep>" end
    local o = {}
    for k, v in pairs(t) do o[tostring(k)] = safe(v, d + 1) end
    return o
end
local dump = {}
for _, k in ipairs({ "HugeRecipes", "HugeCaps", "CosmicCaps", "EquipSlots", "SpacePasses", "Slots", "CappedKinds", "Wish", "Restock", "Spawn", "Pets", "Order", "MaxOwned" }) do dump[k] = safe(I[k]) end
B.post("petinfo_json", HS:JSONEncode(dump))
local GP = require(RS.Modules.GamepassPerks)
B.post("gp_json", HS:JSONEncode(safe(GP)))
B.post("petsdata", game.Players.LocalPlayer:GetAttribute("PetsData"))
print("ok")
