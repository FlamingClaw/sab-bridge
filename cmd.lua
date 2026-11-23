--id:1795403494803
local SAB = getgenv().SAB
local FU, PX = SAB.FU, SAB.PX
local d = PX.data()
local byId = {} for _, p in ipairs(d.pets) do byId[tostring(p.id)] = PX.nice(p.name, p.variant) end
for _, t in ipairs(d.teams) do local n = {} for _, id in ipairs(t.pets) do n[#n + 1] = byId[tostring(id)] or "?" end print("team " .. t.name .. ": " .. table.concat(n, ", ")) end
local ch = FU.plan()
print("changes pending", #ch, "| buildMsg", FU.buildMsg, "| quiet", FU.quiet())
for _, c in ipairs(ch) do local n = {} for _, id in ipairs(c.ids) do n[#n + 1] = byId[id] end print("  would set " .. c.team .. ": " .. table.concat(n, ", ") .. (" (+%.4f)"):format(c.gain)) end
print("fuseMsg", FU.fuseMsg)
for name in pairs(FU.dreamT or {}) do print("  " .. name, FU.status(name, d)) end
print("wish", PX.wishMsg, "| adopt", PX.buyMsg)
for i = 1, #SAB.logAll do local l = SAB.logAll[i] if l:find("FUSE") or l:find("TEAM") or l:find("ADOPT") then print(l) end end
