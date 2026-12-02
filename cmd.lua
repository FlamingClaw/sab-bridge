--id:1796239338089
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local PI = require(RS.Modules.PetInfo)
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local d = SAB.PX and SAB.PX.data() or {}
local g = {}
local f0
for _, p in ipairs(d.pets or {}) do
  if not f0 then local s = {} for k, v in pairs(p) do s[#s + 1] = k .. "=" .. tostring(v) end f0 = table.concat(s, ",") end
  local info = PI.Pets and PI.Pets[p.name] or {}
  local k = tostring(p.size or p.tier or "") .. " " .. tostring(p.variant or p.mutation or "") .. " " .. tostring(p.name) .. " [" .. tostring(info.rarity) .. "]"
  g[k] = g[k] or { n = 0, eq = 0 }
  g[k].n = g[k].n + 1
  if p.equipped or p.eq then g[k].eq = g[k].eq + 1 end
end
local rows = {}
for k, v in pairs(g) do rows[#rows + 1] = k .. " x" .. v.n .. (v.eq > 0 and (" (eq " .. v.eq .. ")") or "") end
table.sort(rows)
local dk = {} for k, v in pairs(d) do if type(v) ~= "table" then dk[#dk + 1] = k .. "=" .. tostring(v) end end
local at = {} for k, v in pairs(LP:GetAttributes()) do if k:lower():find("pet") or k:lower():find("equip") then at[#at + 1] = k .. "=" .. tostring(v) end end
local vk = {} for k in pairs(PI.Variants or PI.Mutations or {}) do vk[#vk + 1] = tostring(k) end
print(B.me, "pets", #(d.pets or {}), "| data", table.concat(dk, ","), "| attrs", table.concat(at, ","), "| variants", table.concat(vk, ","), "| sample", f0)
print(table.concat(rows, " | "))
