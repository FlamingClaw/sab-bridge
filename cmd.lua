--id:1798114340599
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
local PX, FU, TM, C = S.PX, S.FU, S.TM, S.CFG
local d = PX.data()
local L = {}
local function p(...) local t = {...} for i=1,#t do t[i]=tostring(t[i]) end L[#L+1] = table.concat(t, " ") end
local ex = LP:GetAttributes()
p("ver", T.version, "slots", d.slots, "maxOwned", d.maxOwned, "n", #d.pets, "arriving", #(d.arriving or {}), "disc", #(d.discovered or {}), "teamsMax", d.teamsMax)
for k, v in pairs(ex) do if (k:find("Pet") or k:find("Fuse") or k:find("Offline") or k:find("Glaze") or k:find("Trade") or k:find("Trading")) and k ~= "PetsData" then p("  @", k, tostring(v):sub(1,60)) end end
local keys = {} for k in pairs(d) do keys[#keys+1] = k end table.sort(keys) p("dkeys", table.concat(keys, ","))
local by, byId = {}, {}
for _, x in ipairs(d.pets) do byId[tostring(x.id)] = x local k = (x.variant or "") .. " " .. x.name by[k] = (by[k] or 0) + 1 end
local ks = {} for k in pairs(by) do ks[#ks+1] = k end table.sort(ks)
local o = {} for _, k in ipairs(ks) do o[#o+1] = k .. "=" .. by[k] end p("INV", table.concat(o, "; "))
local pk = {} if d.pets[1] then for k, v in pairs(d.pets[1]) do pk[#pk+1] = k .. "=" .. tostring(v) end end p("pet1", table.concat(pk, ","))
local function nm(ids) local c, out, l = {}, {}, {} for _, id in ipairs(ids or {}) do local x = byId[tostring(id)] local k = x and ((x.variant or "") .. " " .. x.name) or "GONE" c[k] = (c[k] or 0) + 1 if x then l[#l+1] = x end end for k, n in pairs(c) do out[#out+1] = n .. "x" .. k end table.sort(out) return table.concat(out, ", "), l end
p("EQUIPPED", (nm(d.equipped)))
for i, t in ipairs(d.teams or {}) do p("TEAM", i, t.name, "|", (nm(t.pets))) end
p("ROLES", "farm=" .. C.TeamNormal, "full=" .. C.TeamFull, "glaze=" .. C.TeamGlaze, "wax=" .. C.TeamWax, "Teams", C.Teams, "AutoBuild", C.AutoBuild, "AutoFuse", C.AutoFuse, "HugeFirst", C.HugeFirst, "GlazeLead", C.GlazeLead, "FarmSpeed", C.FarmSpeed)
p("cur", TM.current and TM.current(d), "want", TM.want, "derbyOn", T.derbyTeamOn(), "allBusy", TM.allBusy(), "buildMsg", FU.buildMsg, "fuseMsg", FU.fuseMsg, "builds", FU.builds, "switches", TM.switches, "glazed", TM.glazed, "finished", TM.finished)
local pets = FU.owned(d)
for _, r in ipairs(FU.ROLES) do
  local name = C[r[1]]
  if name ~= "" then
    local cur
    for _, t in ipairs(d.teams or {}) do if t.name == name then local _, l = nm(t.pets) cur = l end end
    local ids, best = FU.best(r[2], pets, d.slots, {})
    p("BEST", r[2], name, "cur", cur and ("%.4f"):format(FU.score(r[2], cur)) or "none", "best", ("%.4f"):format(best), (nm(ids)))
  end
end
local dr = FU.dream()
for _, t in ipairs(FU.dreamTeams or {}) do p("DREAM", t.role, ("%.4f"):format(t.score), table.concat(t.names, ", ")) end
p("PET", T.pet.msg, "auto", T.pet.auto, "sent", T.pet.sent, "got", T.pet.got, "trades", T.pet.trades, "fused", T.pet.fused, "tr", T.tr.active, T.tr.stage)
for _, l in ipairs(T.log) do if l:find("PET") or l:find("TRADE") or l:find("FUSE") or l:find("pet") then p("LOG", l:sub(1, 200)) end end
p("os", os.time(), "server", math.floor(workspace:GetServerTimeNow()))
print(B.me) for _, l in ipairs(L) do print(l) end
