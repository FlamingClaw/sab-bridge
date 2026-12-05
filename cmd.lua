--id:1796507548251
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" or seen[t] or d > 3 then return tostring(t) end
  seen[t] = true
  local o = {}
  for k, x in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. (type(x) == "table" and ("{" .. dump(x, d + 1, seen) .. "}") or tostring(x)) end
  table.sort(o) return table.concat(o, " ")
end
local out = {}
for _, m in ipairs(RS.Modules:GetChildren()) do
  local n = m.Name:lower()
  if m:IsA("ModuleScript") and (n:find("mult") or n:find("money") or n:find("upgrade") or n:find("rebirth") or n:find("shopproduct") or n:find("prestige")) then
    local ok, v = pcall(require, m)
    out[#out + 1] = m.Name .. ": " .. (ok and dump(v):sub(1, 1500) or "ERR")
  end
end
local a = {} for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("mult") or kl:find("money") or kl:find("rebirth") or kl:find("vip") or kl:find("level") then a[#a + 1] = k .. "=" .. tostring(v):sub(1, 30) end end table.sort(a)
print(B.me, "ATTRS:", table.concat(a, " "), "\n" .. table.concat(out, "\n"))
