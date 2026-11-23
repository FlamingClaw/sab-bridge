--id:1795402740321
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 197528 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 197528 then print("old build still served", #src) return end
loadstring(src)()
task.wait(25)
local SAB = getgenv().SAB
local q = 0 for _ in pairs(SAB.PF.quiet) do q = q + 1 end
print("alive", SAB.S.alive, "running", SAB.S.running, "uiErrs", SAB.S.uiErrs, "quiet conns", q, "boards out", workspace:FindFirstChild("Leaderboards") == nil, "culler frozen", SAB.PF.tc and SAB.PF.tc.old ~= nil)
task.wait(15)
print("dropped", SAB.PF.dropped, "queue", #SAB.PF.dropQ - SAB.PF.dropI + 1, "workspace", #workspace:GetDescendants(), "mem", game:GetService("Stats"):GetTotalMemoryUsageMb())
local FU = SAB.FU
local t0 = os.clock()
local plan = FU.dream()
local t1 = os.clock()
print(("dream %.2f s (wall)"):format(t1 - t0))
for _, t in ipairs(FU.dreamTeams or {}) do print(t.team .. ": " .. table.concat(t.names, ", ")) end
local d = SAB.PX.data()
for name, g in pairs(plan or {}) do print("  " .. name, SAB.FU.status(name, d)) end
print("need", FU.need(), FU.needFor("Big"), "slots", FU.slots())
