--id:1797102113890
--to:all
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local n = 0 for _ in pairs(SAB.SH.drops) do n = n + 1 end
local rain = workspace:FindFirstChild("SquishyRainFolder")
local ad = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:find("ADMIN") then ad[#ad+1] = s:sub(1, 70) end end
local o = {} for i = math.max(1, #ad - 5), #ad do o[#o+1] = ad[i] end
print(B.me, "Shower", tostring(SAB.CFG.Shower), "got", SAB.SH.got, "miss", SAB.SH.miss, "drops", n, "rain kids", rain and #rain:GetChildren(), "team v", T.version, "camp", tostring(T.campFirst), "running", tostring(SAB.S.running), "| admin:", table.concat(o, " / "))
