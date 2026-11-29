--id:1795925775438
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local Cn = T.clan or {}
local parts = {}
local raw = Cn.raw or {}
local tasks = raw.tasks or (raw.data and raw.data.tasks) or {}
for i, t in ipairs(tasks.list or {}) do
  local s = {}
  for k, v in pairs(t) do if type(v) ~= "table" then s[#s + 1] = k .. "=" .. tostring(v) end end
  table.sort(s)
  parts[#parts + 1] = i .. "{" .. table.concat(s, ",") .. "}"
end
local left = {} for k, v in pairs(Cn.left or {}) do left[#left + 1] = k .. "=" .. tostring(v) end
local P = T.pass or {}
local L = {}
for i = math.max(1, #T.log - 8), #T.log do L[#L + 1] = T.log[i] end
print(B.me, "| guild", tostring(Cn.name), "need", tostring(Cn.need), "| left", table.concat(left, ","), "| tasks", table.concat(parts, " "):sub(1, 900),
  "| pass live", tostring(P.live), "need", tostring(P.need), "rank", tostring(P.rank), "top", tostring(T.PASS_TOP), "| NoWax", tostring(SAB.CFG.NoWax), "| log:", table.concat(L, " / "):sub(1, 700))
