--id:1798205867788
--to:trashgame6o9
if B.me ~= "trashgame6o9" then print("no") return end
local G = getgenv() local SAB = G.SAB
local O = G.INC_OBS local pl = {}
if O then for _, e in ipairs(O.place) do if tostring(e.name):find("Frosted") then pl[#pl + 1] = ("st%s@+%d left%d"):format(e.st.Name, e.at - O.t0, e.ends - workspace:GetServerTimeNow()) end end O.alive = false end
if G.INC_EP then G.INC_EP.alive = false end
task.wait(1)
for _, k in ipairs({ "cake", "orange", "macaron", "grape", "popcorn", "muffin" }) do SAB.CFG.Targets[k] = nil end
if SAB.IX._incWant then SAB.IX.want, SAB.IX._incWant = SAB.IX._incWant, nil end
G.SAB_GLAZEPLACE, G.INC_EP, G.INC_OBS = nil, nil, nil
local d = SAB.PX.data() local by, t = {}, {} for _, p in ipairs(d.pets) do by[tostring(p.id)] = (p.variant or "") .. p.name end
for _, x in ipairs(d.teams) do local l = {} for _, id in ipairs(x.pets) do l[#l + 1] = by[tostring(id)] end t[#t + 1] = x.name .. "=" .. table.concat(l, ",") end
local w = {} for _, id in ipairs(d.equipped) do w[#w + 1] = by[tostring(id)] end
print(B.me, "restored; want popcorn", tostring(SAB.IX.want("popcorn")), "best", tostring(SAB.IX.want("frostedanimalcookie")), "placeTeam", SAB.TM.placeTeam(), "editing", tostring(SAB.TM.editing), "running", tostring(SAB.S.running), "worn", table.concat(w, ","), "teams", table.concat(t, " "), "best placed with glaze team:", table.concat(pl, " "))
