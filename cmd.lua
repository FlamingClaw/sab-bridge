--id:1795359758804
local B = ...
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
local SAB = getgenv().SAB
print("HugeRecipe", PI.HugeRecipe, "| recipes", B.ser(PI.HugeRecipes, 3, 30))
local okN, need = pcall(PI.fuseNeed, nil, "Big") print("fuseNeed Big->Huge?", okN, need)
for k, v in pairs(PI) do if type(v) ~= "table" and type(v) ~= "function" then print("PI." .. k, v) end end
print("Variants", B.ser(PI.Variants or PI.VariantMult or PI.variants, 3, 30))
local d = SAB.PX.data()
local byId, have = {}, {}
for _, p in ipairs(d.pets) do byId[tostring(p.id)] = p local k = p.name .. "|" .. (p.variant or "") have[k] = (have[k] or 0) + 1 end
local hv = {} for k, n in pairs(have) do hv[#hv + 1] = k .. "=" .. n end table.sort(hv) print("pets:", table.concat(hv, " "))
for _, t in ipairs(d.teams) do local n = {} for _, id in ipairs(t.pets) do local p = byId[tostring(id)] n[#n + 1] = p and ((p.variant ~= "" and p.variant .. " " or "") .. p.name) or "?" end print("team", t.name, ":", table.concat(n, ", ")) end
local names = {} for n in pairs(PI.Pets) do names[#names + 1] = n end table.sort(names)
for _, n in ipairs(names) do
  local p = PI.Pets[n]
  local a = select(2, pcall(PI.boostValue, n, "")) local b = select(2, pcall(PI.boostValue, n, "Big")) local h = select(2, pcall(PI.boostValue, n, "Huge"))
  print(("%s [%s] %s: base %s big %s huge %s"):format(n, tostring(p.rarity), tostring(p.boost and p.boost.kind), tostring(a), tostring(b), tostring(h)))
end
print("caps", B.ser(PI.Caps, 2, 40))
