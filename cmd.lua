--id:1796491037566
--to:o_oFlame3
local h = game:GetService("LogService"):GetLogHistory()
local seen, o = {}, {}
for i = #h, 1, -1 do
  local m = tostring(h[i].message)
  local ln = m:match("loadstring:(%d+)")
  if ln and not seen[ln] then seen[ln] = true o[#o + 1] = m:sub(1, 300) end
end
print(B.me, table.concat(o, "\n---\n"):sub(1, 3000))
