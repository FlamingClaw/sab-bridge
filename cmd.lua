--id:1796952576868
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" then return tostring(t) end
  if seen[t] or d > 4 then return "{..}" end
  seen[t] = true
  local s = {}
  for k, v in pairs(t) do s[#s + 1] = tostring(k) .. "=" .. (type(v) == "function" and "fn" or dump(v, d + 1, seen)) end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local data = ok and type(st) == "table" and (st.data or st) or {}
local gw = data.gw or {}
print("GW", dump(gw):sub(1, 5000))
local c = data.clan or {}
local ks = {} for k in pairs(c) do ks[#ks+1] = k end table.sort(ks)
print("CLANKEYS", table.concat(ks, ","))
for _, k in ipairs({"members","roster","list","memberList"}) do if c[k] then print("CLAN."..k, dump(c[k]):sub(1, 3000)) end end
-- leaderboards in workspace
local L = {}
for _, m in ipairs(workspace:GetDescendants()) do
  local n = m.Name:lower()
  if (n:find("leader") or n:find("lb")) and (m:IsA("Model") or m:IsA("Folder") or m:IsA("Part")) then L[#L+1] = m:GetFullName() end
  if #L > 30 then break end
end
print("LB objs", table.concat(L, " | "):sub(1, 2000))
