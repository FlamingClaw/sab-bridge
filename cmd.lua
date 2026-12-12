--id:1797116090410
--to:all
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local L = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("no free station") or s:find("sold the") or s:find("HELD") then L[#L+1] = s:sub(10, 100) end end
local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
print(B.me, "held", tostring(LP:GetAttribute("SquishyEquipped")), "hu", tostring(T.hu.name), T.hu.since and math.floor(os.clock() - T.hu.since) or "-", "free", T.freeStations and T.freeStations() or "?", "CFG.Campfire", tostring(SAB.CFG.Campfire), "seated", tostring(hum and hum.Sit), "reason", tostring(SAB.S.reason):sub(1, 70), "|", table.concat(L, " / "):sub(1, 300))
