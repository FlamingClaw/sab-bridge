--id:1794965743529
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 127365 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 127365 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(8)
local SAB = getgenv().SAB
local FU, PX = SAB.FU, SAB.PX
print("running", SAB.S.running, "| AutoFuse", SAB.CFG.AutoFuse, "AutoBuild", SAB.CFG.AutoBuild)
-- dry run: what the optimizer would do with your real pets
print("Big Kitsune value:", select(2, FU.value("Kitsune", "Big")), "| Big Kangaroo:", select(2, FU.value("Kangaroo", "Big")), "| need", FU.need())
local d = PX.data()
local function nm(id) for _, p in ipairs(d.pets) do if tostring(p.id) == id then return PX.nice(p.name, p.variant) end end return "?" end
local plan = FU.plan()
print("changes the optimizer would make:", #plan)
for _, ch in ipairs(plan) do local n = {} for _, id in ipairs(ch.ids) do n[#n+1] = nm(id) end print("  " .. ch.team .. " (" .. ch.role .. ", +" .. string.format("%.4f", ch.gain) .. "): " .. table.concat(n, ", ")) end
for _, t in ipairs(d.teams) do local n = {} for _, id in ipairs(t.pets) do n[#n+1] = nm(tostring(id)) end print("now " .. t.name .. ": " .. table.concat(n, ", ")) end
print("lite watching:", (function() local c = 0 for _ in pairs(SAB.PF.watch) do c = c + 1 end return c end)(), "labels")
