--id:1796520573248
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local e = T.econNow()
local d = T.petD and T.petD() or getgenv().SAB.PX.data()
local des = T.designate(T.inventory(d), T.owedRead())
local by = {}
for _, x in ipairs(des) do local k = x.alt .. ":" .. tostring(x.v) .. " " .. tostring(x.name) by[k] = (by[k] or 0) + 1 end
local l = {} for k, c in pairs(by) do l[#l + 1] = c .. "x " .. k end table.sort(l)
local sh = {} for n, t in pairs(e and e.short or {}) do for who, v in pairs(t) do sh[#sh + 1] = n .. "/" .. who .. ":" .. v.H .. "H" .. v.B .. "B" end end
local w = {} for n in pairs(e and e.wanted or {}) do w[#w + 1] = n end table.sort(w)
local mv = {} for who, ids in pairs(e and e.move or {}) do mv[#mv + 1] = who .. "=" .. #ids end
local sl = {} for who, ids in pairs(e and e.sell or {}) do sl[#sl + 1] = who .. "=" .. #ids end
print(B.me, "v" .. tostring(T.version), "| main pets", #(d.pets or {}), "/", d.maxOwned, "| designated:", table.concat(l, ", "), "| short:", table.concat(sh, ","), "| wanted:", table.concat(w, ","), "| move:", table.concat(mv, ","), "| sell:", table.concat(sl, ","), "| pet msg", tostring(T.pet.msg))
