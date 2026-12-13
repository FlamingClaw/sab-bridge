--id:1797125130962
--to:o_oFlame3,PINKYSAYSG
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local P = SAB.S.plot local n, busy, unl = 0, 0, 0
for _, w in ipairs(P.WaxStations:GetChildren()) do n = n + 1 if w:GetAttribute("HasSquishy") then busy = busy + 1 end if w:GetAttribute("Unlocked") then unl = unl + 1 end end
print(B.me, "attr WaxStations", LP:GetAttribute("WaxStations"), "children", n, "unlocked", unl, "busy", busy)
