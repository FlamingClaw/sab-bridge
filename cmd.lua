--id:1795925768512
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local RS = game:GetService("ReplicatedStorage")
local SI = require(RS.Modules.SquishyInfo)
local known = { Common=1, Rare=1, Epic=1, Legendary=1, Mythic=1, Celestial=1, Divine=1, Dream=1, ["Sugar Rush"]=1, Picnic=1, Dotonbori=1, Limited=1 }
local rc, newr = {}, {}
local n = 0
for name, v in pairs(SI) do
  if type(v) == "table" then
    n = n + 1
    local r = tostring(v.rarity)
    rc[r] = (rc[r] or 0) + 1
    if not known[r] then newr[#newr + 1] = name .. "=" .. r end
  end
end
local rl = {} for r, c in pairs(rc) do rl[#rl + 1] = r .. ":" .. c end table.sort(rl)
local lim = {}
for k in pairs(SAB.IX and SAB.IX.limNames or {}) do lim[#lim + 1] = k end
for k in pairs(T.LIMITED or {}) do lim[#lim + 1] = "T:" .. k end
table.sort(lim)
local cfg = {}
for _, m in ipairs(RS.Modules:GetDescendants()) do
  if m:IsA("ModuleScript") and m.Name:match("^%u%a+Config$") then
    local ok, c = pcall(require, m)
    if ok and type(c) == "table" and (c.freeButter or c.paidButter) then
      cfg[#cfg + 1] = m.Name .. "{free=" .. tostring(c.freeButter) .. ",paid=" .. tostring(c.paidButter) .. "}"
    end
  end
end
local limSI = {}
for name, v in pairs(SI) do if type(v) == "table" and (v.rarity == "Limited" or v.limited) then limSI[#limSI + 1] = name end end
print(B.me, "| SI count", n, "| rarities", table.concat(rl, " "), "| NEW rarities:", #newr > 0 and table.concat(newr, ","):sub(1, 400) or "none",
  "| limNames", table.concat(lim, ","), "| cfg", table.concat(cfg, " "), "| SI limited", table.concat(limSI, ","))
