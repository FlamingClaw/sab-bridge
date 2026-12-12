--id:1797102248115
--to:all
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local was = SAB.S.running
if not SAB.S.running and not T.tr.active then SAB.S.running = true end
local n = 0 for _ in pairs(SAB.SH.drops) do n = n + 1 end
local ad = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:find("ADMIN") or s:find("SHOWER") or s:find("shower") then ad[#ad+1] = s:sub(1, 80) end end
local o = {} for i = math.max(1, #ad - 6), #ad do o[#o+1] = ad[i] end
print(B.me, "running was", tostring(was), "now", tostring(SAB.S.running), "SH got", SAB.SH.got, "drops", n, "snapAt", tostring(SAB.IX.snapAt), "W", tostring(game:GetService("ReplicatedStorage"):GetAttribute("AdminShowWeather")), "| " .. table.concat(o, " / "))
