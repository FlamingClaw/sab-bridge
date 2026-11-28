--id:1795862263621
--to:FlamedYou2
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
print(B.me, "g:", T.g.msg, "gives", T.g.gives, "buys", T.g.buys, "pulls", T.g.pulls, "| open:", table.concat(T.clan.texts or {}, " ; "), "| status:", SAB.S.reason, "| held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")))
for i = math.max(1, #T.log - 8), #T.log do print("  ", T.log[i]) end
