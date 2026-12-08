--id:1796710209282
--to:FlamedYou2
local T = getgenv().SAB_TEAM
local L = {}
for _, s in ipairs(T.peers()) do L[#L + 1] = ("%s fill=%s/%s free=%s hold=%s fresh=%s"):format(s.name, tostring(s.fill), tostring(s.fcap), tostring(s.free), tostring(s.holding), tostring(s.fresh)) end
local taker = T.bestTaker and T.bestTaker()
print(B.me, "held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")), "| taker", taker and taker.name or "nil", "| ", table.concat(L, " ; "))
