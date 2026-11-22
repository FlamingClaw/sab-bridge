--id:1795329421513
local SAB = getgenv().SAB
local t = {}
for n, w in pairs(SAB.CFG.Pets) do t[#t + 1] = ("[%q] = { b = %s, w = %s, g = %s, f = %d },"):format(n, tostring(w.b == true), tostring(w.w == true), tostring(w.g == true), tonumber(w.f) or 0) end
table.sort(t) print(table.concat(t, "\n"))
print("PetBuy", SAB.CFG.PetBuy, "PetWish", SAB.CFG.PetWish, "AutoFuse", SAB.CFG.AutoFuse)
