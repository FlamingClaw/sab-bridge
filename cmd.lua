--id:1796490620608
--to:o_oFlame3
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local function around(list, label)
  local first
  for i, l in ipairs(list) do if tostring(l):find("stack overflow") then first = i break end end
  if not first then return label .. ": none of " .. #list end
  local o = {}
  for i = math.max(1, first - 12), math.min(#list, first + 2) do o[#o + 1] = tostring(list[i]):sub(1, 160) end
  return label .. " (first at " .. first .. "/" .. #list .. "):\n  " .. table.concat(o, "\n  ")
end
print(B.me, "\n" .. around(T.log, "TEAM") .. "\n" .. around(SAB.logAll or {}, "CHURN"))
