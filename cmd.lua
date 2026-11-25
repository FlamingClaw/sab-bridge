--id:1795647665067
--to:o_oFlame3
local SAB = getgenv().SAB
local L = SAB.logAll
local c = {}
local first, last
for _, l in ipairs(L) do
  local t = typeof(l) == "table" and (l.t or "") or tostring(l)
  local n = t:match("ROLL (%w+)")
  if n then c[n] = (c[n] or 0) + 1 first = first or t:sub(1, 8) last = t:sub(1, 8) end
end
local o = {} for k, v in pairs(c) do o[#o+1] = k .. "=" .. v end table.sort(o)
print(B.me, "rolls seen", first, "->", last, table.concat(o, ", "))
print("pad now:", SAB.S.plot:FindFirstChild("RolledSquishy") and #SAB.S.plot.RolledSquishy:GetChildren())
for i = math.max(1, #L - 10), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
