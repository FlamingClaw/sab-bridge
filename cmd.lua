--id:1796900163644
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local F = T.fill or {}
print(B.me, ("inc %.3g cash %.3g"):format(LP:GetAttribute("IncomePerSecond") or 0, LP.MoneyValue.Value), "| upmax", tostring(T.up and T.up.max), "| fill", tostring(F.best), "/", tostring(F.cap), "| free", (function() local ok, n = pcall(function() return T.freeStations and T.freeStations() end) return tostring(n) end)(), "| gxp", tostring(SAB.CFG.GuildXpBuy), "| glazeHere", tostring(T.glazeHere), "drop", tostring(T.dropBest), "| camp", tostring(SAB.CFG.Campfire), tostring(T.campFirst), "| roll", tostring(LP:GetAttribute("PetRollSpeed")), "inc", tostring(LP:GetAttribute("PetIncomeMult")), "| dp", T.dp.pulls, "| island", tostring(LP:GetAttribute("Island")))
