--id:1795689699901
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local SAB = getgenv().SAB
local to, ids = T.petsToSend()
local d = SAB.PX.data()
local names = {}
local byId = {} for _, p in ipairs(d.pets or {}) do byId[tostring(p.id)] = p end
for _, id in ipairs(ids or {}) do local p = byId[tostring(id)] names[#names+1] = p and SAB.PX.nice(p.name, p.variant) or id end
print(B.me, "would send to", to and to.name or "nobody", ":", table.concat(names, ", "))
print("plan:", table.concat(T.planList(), ", "))
local keep = 0 for _, tm in ipairs(d.teams or {}) do keep = keep + #(tm.pets or {}) end
print("pets", #(d.pets or {}), "| in saved teams (with repeats)", keep, "| petScore", T.petScore())
for _, s in ipairs(T.peers()) do print("  peer", s.name, "pets", s.pets, "/", s.petMax, "score", s.petScore, "trading", s.trading) end
local P = 0 for n, w in pairs(SAB.CFG.Pets) do if w.b then P = P + 1 end end
print("adopt ticks", P, "| buy:", SAB.PX.buyMsg)
