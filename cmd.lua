--id:1794963693374
local B = ...
local LP = game.Players.LocalPlayer
local d = game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData"))
print("slots", d.slots, "equipBought", LP:GetAttribute("PetEquipBought"), "owned", #d.pets, "/", d.maxOwned)
local c = {}
for _, p in ipairs(d.pets) do local k = (p.variant ~= "" and p.variant .. " " or "") .. p.name c[k] = (c[k] or 0) + 1 end
local t = {} for k, v in pairs(c) do t[#t+1] = k .. " x" .. v end table.sort(t)
print(table.concat(t, ", "))
for i, tm in ipairs(d.teams) do
  local names = {}
  for _, id in ipairs(tm.pets) do for _, p in ipairs(d.pets) do if p.id == id then names[#names+1] = (p.variant ~= "" and "Big " or "") .. p.name end end end
  print("team", i, tm.name, table.concat(names, ", "))
end
print("equipped", table.concat(d.equipped, ","), "FusePass", tostring(LP:GetAttribute("FusePass")), "BestRarity", LP:GetAttribute("BestRarity"))
