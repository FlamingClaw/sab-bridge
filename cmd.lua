--id:1795985685366
--to:o_oFlame3
-- the saved teams (names + sizes), what FU.best would build now, and the AutoBuild switch
local SAB = getgenv().SAB
local FU, PX, CFG = SAB.FU, SAB.PX, SAB.CFG
local d = PX.data()
local byId = {}
for _, p in ipairs(d.pets or {}) do byId[tostring(p.id)] = p end
local function nm(id) local p = byId[tostring(id)] return p and (((p.variant or "") ~= "" and p.variant .. " " or "") .. p.name) or ("?" .. tostring(id)) end
local out = {}
for _, t in ipairs(d.teams or {}) do
  local l = {} for _, id in ipairs(t.pets or {}) do l[#l + 1] = nm(id) end
  out[#out + 1] = tostring(t.name) .. "[" .. table.concat(l, ", ") .. "]"
end
local eq = {} for _, id in ipairs(d.equipped or {}) do eq[#eq + 1] = nm(id) end
local list = FU.owned(d)
local best = {}
for _, r in ipairs({ "farm", "full", "glaze", "wax" }) do
  local ok, ids, sc = pcall(FU.best, r, list, FU.slots())
  local l = {} for _, id in ipairs(ok and ids or {}) do l[#l + 1] = nm(id) end
  best[#best + 1] = r .. "(" .. string.format("%.4f", tonumber(sc) or 0) .. ")[" .. table.concat(l, ", ") .. "]"
end
print(B.me, "AutoBuild", tostring(CFG.AutoBuild), "Teams", tostring(CFG.Teams), "| saved:", table.concat(out, " "), "| worn:", table.concat(eq, ", "), "| FU.best now:", table.concat(best, " "))
