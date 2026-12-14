--id:1797278100788
--to:o_oFlame3,FlamedYou2
local SAB = getgenv().SAB local PX = SAB.PX
local d = PX.data()
if not d then print(B.me, "no pet data") return end
local own = {} for _, p in ipairs(d.pets or {}) do own[tostring(p.id)] = p end
local function desc(id) local p = own[tostring(id)] return p and (tostring(p.name or p.kind or p.n) .. (p.huge and "H" or "") .. (p.variant and ("/" .. tostring(p.variant)) or "")) or ("MISSING:" .. tostring(id)) end
local eq = {} for _, id in ipairs(d.equipped or {}) do eq[#eq+1] = desc(id) end
local tl = {}
for _, t in ipairs(d.teams or {}) do local ps = {} for _, id in ipairs(t.pets or {}) do ps[#ps+1] = desc(id) end tl[#tl+1] = t.name .. "[" .. table.concat(ps, ",") .. "]" end
local keys = {} for k in pairs(d) do keys[#keys+1] = k end
print(B.me, "pets", #(d.pets or {}), "equipped:", table.concat(eq, ","), "| teams:", table.concat(tl, " "), "| keys:", table.concat(keys, ","))
