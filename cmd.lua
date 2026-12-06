--id:1796520596666
--to:o_oFlame3
local SAB = getgenv().SAB
local d = SAB.PX and (type(SAB.PX.data) == "function" and SAB.PX.data() or SAB.PX.data)
local byId = {} for _, p in ipairs(d and d.pets or {}) do byId[p.id] = (p.variant ~= "" and p.variant .. " " or "") .. p.name end
local o = {}
for i, t in pairs(d and d.teams or {}) do local n = {} for _, id in ipairs(type(t) == "table" and (t.pets or t) or {}) do n[#n + 1] = byId[tostring(id)] or tostring(id) end o[#o + 1] = "T" .. tostring(i) .. ": " .. table.concat(n, ", ") end
local eq = {} for _, id in ipairs(d and d.equipped or {}) do eq[#eq + 1] = byId[tostring(id)] or tostring(id) end
table.sort(o)
print(B.me, "EQUIPPED:", table.concat(eq, ", "), "\n" .. table.concat(o, "\n"))
