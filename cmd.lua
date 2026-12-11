--id:1796979937661
--to:o_oFlame3,Trashgame6o9o,GrayHairedFairy
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local tl = {} for i = math.max(1, #T.log - 5), #T.log do tl[#tl+1] = tostring(T.log[i]):sub(1, 110) end
print(B.me, "place", game.PlaceId, "players", #game.Players:GetPlayers(), "island", tostring(LP:GetAttribute("Island")), "held", tostring(LP:GetAttribute("SquishyEquipped")), "inc", ("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0), "reason", tostring(SAB.S.reason):sub(1, 140), "capHit", tostring(SAB.S.capHit), "capIn", SAB.S.capAt and math.floor(SAB.S.capAt + 300 - tick()) or "-", "\n" .. table.concat(tl, "\n"))
