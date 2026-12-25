--id:1798205765647
--to:all
local SAB = getgenv().SAB local TM = SAB.TM
local n, g = TM.glazeCount() local k = {} for a, b in pairs(g or {}) do k[#k + 1] = a .. b end
local l, w = {}, {}
for _, s in ipairs(SAB.logAll) do s = tostring(s) local h = s:sub(1, 5)
  if s:find("wax done on") then l[#l + 1] = h .. " done" .. (s:match("station (%d+)") or "") elseif s:find("INDEX:.*%(") then l[#l + 1] = h .. " *" .. (s:match("%(([^%)]+)%)") or "?") .. "*" elseif s:find("WAXED") then w[#w + 1] = h .. "@" .. (s:match(" at (%d+)") or "") elseif s:find("did not come on") then w[#w + 1] = h .. "NOTEAM" end end
print(B.me, os.date("%H:%M"), "finished", TM.finished, "stack glazed", n, table.concat(k, " "), "|", table.concat(l, " "), "| waxed", table.concat(w, " "))
