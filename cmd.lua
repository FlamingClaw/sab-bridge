--id:1798205130660
--to:o_oFlame3,trashgame6o9
local SAB = getgenv().SAB local TM = SAB.TM local LP = game:GetService("Players").LocalPlayer
local n, g = TM.glazeCount() local k = {} for a, b in pairs(g or {}) do k[#k + 1] = a .. b end
local l = {} for i = math.max(1, #SAB.logAll - 80), #SAB.logAll do local s = tostring(SAB.logAll[i]) if s:find("GLAZED") or s:find("no glaze") then l[#l + 1] = s:sub(1, 8) .. (s:find("GLAZED") and "G" or "-") .. (s:match("station (%d+)") or "") end end
local e = {} local t = workspace:GetServerTimeNow() for _, w in ipairs(TM.list or {}) do e[#e + 1] = math.floor((w.ends - t) / 60) end
print(B.me, os.date("%H:%M:%S"), "TM finished", TM.finished, "glazed", TM.glazed, "stack glazed", n, table.concat(k, " "), "log", table.concat(l, " "), "ends", table.concat(e, ","), "ver", getgenv().SAB_TEAM.version, "money", LP.leaderstats.Money.Value)
