--id:1796488855362
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" or seen[t] or d > 3 then return tostring(t) end
  seen[t] = true
  local o = {}
  for k, v in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. (type(v) == "table" and ("{" .. dump(v, d + 1, seen) .. "}") or tostring(v)) end
  table.sort(o) return table.concat(o, " ")
end
local out = {}
for _, n in ipairs({ "AdminShowConfig", "ServerLuckConfig", "AdminMessageTime", "FriendBoost" }) do
  local ok, m = pcall(require, RS.Modules[n])
  out[#out + 1] = n .. ": " .. (ok and dump(m):sub(1, 1500) or ("ERR " .. tostring(m)))
end
local ok, src = pcall(decompile, RS.AdminAbuseClient)
if ok then
  writefile("SAB/dec_AdminAbuseClient.txt", src)
  local L = {}
  for line in src:gmatch("[^\n]+") do if line:find("Remote") or line:find("Attribute") or line:find("Invoke") or line:find("Fire") or line:find("OnClientEvent") then L[#L + 1] = line:gsub("^%s+", ""):sub(1, 140) end end
  out[#out + 1] = "AdminAbuseClient (" .. #src .. "): " .. table.concat(L, " || "):sub(1, 2500)
end
print(B.me, table.concat(out, "\n"))
