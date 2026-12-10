--id:1796900484159
--to:all
local SAB = getgenv().SAB
local PI = SAB.PX.info()
local out = {}
for n, p in pairs(PI.Pets) do if n:lower():find("seahorse") or n:lower():find("nebula") then local b = p.boost or {} out[#out+1] = n .. " r=" .. tostring(p.rarity) .. " price=" .. tostring(p.price) .. " kind=" .. tostring(b.kind) .. " v=" .. tostring(b.value) .. " shop=" .. tostring(p.shop or p.inShop or p.buyable) end end
local d = SAB.PX.data()
local c = {} for _, p in ipairs(d.pets or {}) do if p.name:lower():find("seahorse") then local k = (p.variant ~= "" and p.variant or "N") c[k] = (c[k] or 0) + 1 end end
local cs = {} for k, v in pairs(c) do cs[#cs+1] = k .. "=" .. v end
print(B.me, table.concat(out, " ; "), "| mine:", table.concat(cs, ","), "| pets", #(d.pets or {}), "/", tostring(d.maxOwned))
