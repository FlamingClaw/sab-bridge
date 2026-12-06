--id:1796522239306
--to:all
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local d = SAB.PX and (type(SAB.PX.data) == "function" and SAB.PX.data() or SAB.PX.data)
local byId, sn = {}, 0 for _, p in ipairs(d and d.pets or {}) do byId[p.id] = (p.variant ~= "" and p.variant .. " " or "") .. p.name if p.name == "Snail" and p.variant == "Huge" then sn = sn + 1 end end
local tm = {} for i, t in pairs(d and d.teams or {}) do if tostring(t.name) == "farm" then for _, id in ipairs(t.pets or {}) do tm[#tm + 1] = byId[tostring(id)] or id end end end
print(B.me, "Huge Snails owned", sn, "| saved farm team:", table.concat(tm, ","), "| wearing:", tostring(SAB.TM.current()), "| PetLongWax", tostring(LP:GetAttribute("PetLongWax")))
