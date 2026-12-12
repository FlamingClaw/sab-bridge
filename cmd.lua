--id:1797114994971
--to:all
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local d = SAB.PX.data()
local byId = {} for _, p in ipairs(d.pets or {}) do byId[tostring(p.id)] = p end
local eq = {} for _, id in ipairs(d.equipped or {}) do local p = byId[tostring(id)] eq[#eq+1] = p and ((p.variant or "") .. p.name) or tostring(id) end
local P = SAB.S.plot local busy = 0 for _, w in ipairs(P.WaxStations:GetChildren()) do if w:GetAttribute("HasSquishy") then busy = busy + 1 end end
print(B.me, "held", tostring(LP:GetAttribute("SquishyEquipped")), "stations", busy, "pets", #(d.pets or {}), "eq", #eq, table.concat(eq, ","), "| reason", tostring(SAB.S.reason):sub(1, 100), "| due", tostring(pcall(T.derbyDue) and T.derbyDue()))
