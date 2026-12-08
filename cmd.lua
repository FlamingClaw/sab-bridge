--id:1796711599493
--to:all
local SAB = getgenv().SAB
local d = SAB.PX.data()
local c = {}
for _, p in ipairs(d.pets or {}) do local k = (p.variant ~= "" and p.variant or "N") .. p.name c[k] = (c[k] or 0) + 1 end
local L = {} for k, n in pairs(c) do if k:find("StarWhale") or k:find("Ostrich") or k:find("Capybara") then L[#L+1] = n .. " " .. k end end
table.sort(L)
local out = ""
if B.me == "o_oFlame3" then
  local PI = SAB.PX.info()
  local function bs(n) local p = PI.Pets[n] local b = p and p.boost or {} local t = {} for k, v in pairs(b) do t[#t+1] = k .. "=" .. tostring(v) end return n .. "{" .. table.concat(t, ",") .. " r=" .. tostring(p and p.rarity) .. "}" end
  out = bs("StarWhale") .. " " .. bs("Capybara") .. " " .. bs("Ostrich") .. " " .. bs("Kitsune") .. " " .. bs("Eagle")
  local hc = {} for k, v in pairs(PI.HugeCaps or {}) do hc[#hc+1] = k .. "=" .. tostring(v) end
  local cp = {} for k, v in pairs(PI.Caps or {}) do cp[#cp+1] = k .. "=" .. tostring(v) end
  local vm = {} for k, v in pairs(PI.Variants or PI.VariantMult or {}) do vm[#vm+1] = tostring(k) .. "=" .. (type(v) == "table" and (tostring(v.mult or v.boost or v.scale)) or tostring(v)) end
  out = out .. " | HugeCaps " .. table.concat(hc, " ") .. " | Caps " .. table.concat(cp, " ") .. " | variants " .. table.concat(vm, " ")
end
print(B.me, "slots", tostring(SAB.FU.slots and SAB.FU.slots()), "|", table.concat(L, ", "), "|", out)
