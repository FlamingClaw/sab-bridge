--id:1798204661046
--to:trashgame6o9
local E = getgenv().INC_EP
local n, g, s = E.count()
local LP = game:GetService("Players").LocalPlayer
local O = getgenv().INC_OBS
print(B.me, "arm", E.arm, ("%ds"):format(os.clock() - E.t0), "alive", tostring(E.alive), "placed", E.place, "finished", E.fin, "stored", E.n0, "->", n, "glazed", E.g0, "->", g, s, "|", table.concat(E.log, " "), "| waxing", LP:GetAttribute("WaxingCount"), "held", tostring(LP:GetAttribute("SquishyEquipped")), "S.running", tostring(getgenv().SAB.S.running), "obs", O and #O.place, "pulls", LP:GetAttribute("PetPullCount"), "pad", tostring(getgenv().SAB_TEAM.padName and getgenv().SAB_TEAM.padName()), "camp", tostring(LP:GetAttribute("CampfireBoost")), "open", tostring(E.open), "want", tostring(getgenv().SAB.IX.want("cookie")), tostring(getgenv().SAB.IX.want("popcorn")), "mode", tostring(getgenv().SAB_TEAM.mode))
