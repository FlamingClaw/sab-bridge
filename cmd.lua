--id:1795711990500
--to:all
local ok = pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dc6a46dfd50e919458589501f70543d9bea1a5db/team.lua"))() end)
local T = getgenv().SAB_TEAM
T.pet.auto = false
task.wait(8)
print(B.me, "team v" .. T.version, "loaded", ok)
if B.me ~= "o_oFlame3" then print("  goal:", T.goalText()) return end
local SAB = getgenv().SAB
local d = SAB.PX.data()
local inv = T.inventory(d)
local tg = T.targets()
local tl = {} for n in pairs(tg) do tl[#tl+1] = n end table.sort(tl)
print("targets:", table.concat(tl, ","))
for _, n in ipairs(tl) do local e = inv[n] if e then print(("  main %s: all r%d b%d h%d | spare r%d b%d h%d | goal %s"):format(n, e.all[""], e.all.Big, e.all.Huge, #e.spare[""], #e.spare.Big, #e.spare.Huge, (function() local g = SAB.FU.goal(n) return g and (g[""] .. "/" .. g.Big .. "/" .. g.Huge) or "-" end)())) end end
local owed = T.owedRead()
local des = T.designate(inv, owed)
for _, x in ipairs(des) do print("  designate", x.v, x.name, "->", x.alt) end
