--id:1797103115663
--to:all
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local P = SAB.S.plot local busy, n = 0, 0
for _, w in ipairs(P.WaxStations:GetChildren()) do n = n + 1 if w:GetAttribute("HasSquishy") then busy = busy + 1 end end
print(B.me, "stations", busy .. "/" .. n, "held", tostring(LP:GetAttribute("SquishyEquipped")), "BEST", T.BEST, "fill", tostring(T.fill and T.fill.best), "| reason", tostring(SAB.S.reason):sub(1, 90), "| mode", tostring(T.mode):sub(1, 90))
