--id:1797119965763
--to:GrayHairedFairy,Lightning_God121,PINKYSAYSG,SeatOnMyPickle,FlamedYou2
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local d = SAB.PX.data()
local byId = {} local huge = {} for _, p in ipairs(d.pets or {}) do byId[tostring(p.id)] = p if p.variant == "Huge" then huge[p.name] = (huge[p.name] or 0) + 1 end end
local eq = {} for _, id in ipairs(d.equipped or {}) do local p = byId[tostring(id)] eq[#eq+1] = p and ((p.variant or "") .. p.name) or tostring(id) end
local h = {} for k, v in pairs(huge) do h[#h+1] = k .. "=" .. v end table.sort(h)
print(B.me, "rs", tostring(LP:GetAttribute("PetRollSpeed")), "teamOn", tostring(T.derbyTeamOn()), "eq", table.concat(eq, ","), "| Huges", table.concat(h, ","))
