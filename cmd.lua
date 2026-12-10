--id:1796944794921
--to:all
local SAB = getgenv().SAB
local I = SAB.PX.info()
local d = SAB.PX.data()
local c, h = {}, 0
for _, p in ipairs(d.pets or {}) do
  local r = I.Pets[p.name] and I.Pets[p.name].rarity
  if r == "Exotic" then
    if (p.variant or "") == "Huge" then h = h + 1 else local k = (p.variant ~= "" and p.variant or "Normal") .. " " .. p.name c[k] = (c[k] or 0) + 1 end
  end
end
local L = {} for k, n in pairs(c) do L[#L+1] = n .. "x " .. k end table.sort(L)
print(B.me, "Exotic Huges kept", h, "| to remove:", table.concat(L, ", "))
