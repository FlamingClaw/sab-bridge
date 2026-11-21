--id:1795290539901
local B = ...
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
print("Caps", B.ser(PI.Caps, 2, 40))
print("CosmicCaps", B.ser(PI.CosmicCaps, 2, 40))
print("CappedKinds", B.ser(PI.CappedKinds, 2, 40))
print("Restock", B.ser(PI.Restock, 2, 40), "| Wish", B.ser(PI.Wish, 2, 20))
for _, n in ipairs({ "Ostrich", "Tiger", "StarWhale" }) do
  local okA, a = pcall(PI.boostValue, n, nil) local okB, b = pcall(PI.boostValue, n, "Big") local okC, c = pcall(PI.boostValue, n, "Huge")
  print(n, "base", a, "big", b, "huge", c, "| capGroup", pcall(PI.capGroup, n))
end
local SAB = getgenv().SAB
local t = {} for n, w in pairs(SAB.CFG.Pets) do t[#t + 1] = n .. "{" .. (w.b and "b" or "") .. (w.g and "g" or "") .. (w.w and "w" or "") .. (w.f and ("f" .. w.f) or "") .. "}" end table.sort(t)
print("CFG.Pets:", table.concat(t, " "))
print("PetBuy", SAB.CFG.PetBuy, "PetWish", SAB.CFG.PetWish, "AutoFuse", SAB.CFG.AutoFuse, "AutoBuild", SAB.CFG.AutoBuild)
local kinds = {} for n, p in pairs(PI.Pets) do if type(p) == "table" and p.boost then kinds[#kinds + 1] = n .. "=" .. p.boost.kind .. ":" .. tostring(p.boost.value) .. "[" .. tostring(p.rarity) .. "]" end end table.sort(kinds)
B.post("petkinds", table.concat(kinds, "\n"))
local okW, aw = pcall(PI.activeWish) print("activeWish", okW, aw)
