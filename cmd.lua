--id:1798205851601
--to:trashgame6o9
if B.me ~= "trashgame6o9" then print("no") return end
local G = getgenv() local E = G.INC_EP local SAB = G.SAB
local n, g, s = E.count()
local LP = game:GetService("Players").LocalPlayer
print(B.me, "arm", E.arm, "since BASE: finished", E.fin - (E.finAt or 0), "stored", E.n0, "->", n, "glazed", E.g0, "->", g, s, "| in flight", E.place - E.fin, table.concat(E.log, " "))
