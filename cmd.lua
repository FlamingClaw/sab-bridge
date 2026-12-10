--id:1796944354890
--to:o_oFlame3
local CC = require(game.ReplicatedStorage:FindFirstChild("ClanConfig", true))
local out = {}
for k, v in pairs(CC) do if type(v) ~= "table" and type(v) ~= "function" then out[#out+1] = k .. "=" .. tostring(v) end end
local lv = {}
local L = CC.levels or CC.Levels or CC.xpLevels
if type(L) == "table" then for i, x in ipairs(L) do lv[#lv+1] = i .. ":" .. (type(x) == "table" and ((x.xp or x.need or x.total or "?") .. "/" .. tostring(x.reward or x.perk or x.text or "")) or tostring(x)) end end
local sh = {}
for k, v in pairs(CC.shop or CC.Shop or {}) do if type(v) == "table" then sh[#sh+1] = tostring(v.id or k) .. "=" .. tostring(v.cost or v.price) .. ":" .. tostring(v.xp or v.text or "") end end
print(B.me, table.concat(out, " "), "| levels", table.concat(lv, " "), "| shop", table.concat(sh, " "))
