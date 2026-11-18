--id:1794963820436
local B = ...
local LP = game.Players.LocalPlayer
local d = game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData"))
local function nameOf(id) for _, p in ipairs(d.pets) do if p.id == id then return (p.variant ~= "" and "Big " or "") .. p.name end end return "?" .. id end
print("equipped:", (function() local n = {} for _, id in ipairs(d.equipped) do n[#n+1] = nameOf(id) end return table.concat(n, ", ") end)())
print("teams type:", typeof(d.teams), "count", #d.teams)
for k, tm in pairs(d.teams) do local n = {} for _, id in ipairs(tm.pets or {}) do n[#n+1] = nameOf(id) end print("team key", k, tm.name, table.concat(n, ", ")) end
local R = game.ReplicatedStorage.Remotes.PetRequest
print("teamSave 2 again ->", B.ser(R:InvokeServer("teamSave", 2), 2))
