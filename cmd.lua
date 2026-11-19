--id:1795073051069
local B = ...
local SAB = getgenv().SAB
local PX, FU, TM, CFG = SAB.PX, SAB.FU, SAB.TM, SAB.CFG
local d = PX.data()
print("pets", #d.pets, "/", d.maxOwned, "equip slots", d.maxEquipped or d.equipSlots or "?", "FusePass", game.Players.LocalPlayer:GetAttribute("FusePass"))
local by = {}
for _, p in ipairs(d.pets) do local k = (p.variant ~= "" and p.variant .. " " or "") .. p.name by[k] = (by[k] or 0) + 1 end
local ks = {} for k, n in pairs(by) do ks[#ks+1] = k .. " x" .. n end table.sort(ks) print(table.concat(ks, ", "))
local function nm(id) for _, p in ipairs(d.pets) do if tostring(p.id) == tostring(id) then return PX.nice(p.name, p.variant) end end return "?" .. tostring(id) end
for _, t in ipairs(d.teams) do local n = {} for _, id in ipairs(t.pets) do n[#n+1] = nm(id) end print("team " .. t.name .. ": " .. table.concat(n, ", ")) end
print("roles: normal", CFG.TeamNormal, "full", CFG.TeamFull, "glaze", CFG.TeamGlaze, "wax", CFG.TeamWax, "| AutoBuild", CFG.AutoBuild, "AutoFuse", CFG.AutoFuse)
print("wearing", TM.current())
local plan = FU.plan()
print("optimizer changes:", #plan)
for _, ch in ipairs(plan) do local n = {} for _, id in ipairs(ch.ids) do n[#n+1] = nm(id) end print("  " .. ch.team .. " (" .. ch.role .. ", +" .. string.format("%.4f", ch.gain) .. "): " .. table.concat(n, ", ")) end
print("fuse goals:")
for name, w in pairs(CFG.Pets) do print("  " .. name, "buy", tostring(w.b), "big", tostring(w.g), "wish", tostring(w.w), "fuse goal", tostring(w.f), "|", FU.status(name)) end
