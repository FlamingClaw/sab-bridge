--id:1795977325542
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" then return tostring(t) end
  if seen[t] or d > 5 then return "{..}" end
  seen[t] = true
  local s = {}
  for k, v in pairs(t) do s[#s + 1] = tostring(k) .. "=" .. (type(v) == "function" and "fn" or dump(v, d + 1, seen)) end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
local out = {}
for _, m in ipairs(RS:GetDescendants()) do
  local n = m.Name:lower()
  if n:find("derby") or n:find("race") or n:find("clan") or n:find("guild") then
    if m:IsA("ModuleScript") then
      local ok, c = pcall(require, m)
      out[#out + 1] = "MODULE " .. m:GetFullName() .. " = " .. (ok and dump(c):sub(1, 6000) or ("ERR " .. tostring(c)))
    else
      out[#out + 1] = m.ClassName .. " " .. m:GetFullName()
    end
  end
end
for _, l in ipairs(out) do print(l) end
-- guild state: anything derby-ish
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local data = ok and type(st) == "table" and (st.data or st) or {}
local keys = {} for k in pairs(data) do keys[#keys + 1] = tostring(k) end table.sort(keys)
print("CLAN STATE KEYS:", table.concat(keys, ","))
for k, v in pairs(data) do if tostring(k):lower():find("derby") or tostring(k):lower():find("race") or tostring(k):lower():find("event") then print("STATE." .. tostring(k), dump(v):sub(1, 3000)) end end
-- player attributes with derby
local at = {} for k, v in pairs(LP:GetAttributes()) do if k:lower():find("derby") or k:lower():find("race") then at[#at + 1] = k .. "=" .. tostring(v) end end
print("ATTRS:", table.concat(at, ","))
local wat = {} for k, v in pairs(workspace:GetAttributes()) do wat[#wat + 1] = k .. "=" .. tostring(v) end
print("WORKSPACE ATTRS:", table.concat(wat, ","):sub(1, 1500))
