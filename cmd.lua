--id:1795408635577
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 200526 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 200526 then print("old build still served", #src) return end
loadstring(src)()
task.wait(25)
local SAB = getgenv().SAB
local q = 0 for _ in pairs(SAB.PF.quiet) do q = q + 1 end
print("alive", SAB.S.alive, "running", SAB.S.running, "uiErrs", SAB.S.uiErrs, "quiet conns", q, "boards out", workspace:FindFirstChild("Leaderboards") == nil, "culler frozen", SAB.PF.tc and SAB.PF.tc.old ~= nil)
task.wait(15)
print("dropped", SAB.PF.dropped, "queue", #SAB.PF.dropQ - SAB.PF.dropI + 1, "workspace", #workspace:GetDescendants(), "mem", game:GetService("Stats"):GetTotalMemoryUsageMb())
task.wait(8)
print("PetModels now", #workspace.PetModels:GetChildren())
for i = 1, #SAB.logAll do local l = SAB.logAll[i] if l:find("NO ANIMATIONS") then print(l) end end
-- the next adoption anywhere in the server should go home at once: watch 90 s
local pm = workspace.PetModels
local adds, gone = 0, 0
local c1 = pm.ChildAdded:Connect(function() adds = adds + 1 end)
local c2 = pm.ChildRemoved:Connect(function() gone = gone + 1 end)
task.wait(90)
c1:Disconnect() c2:Disconnect()
print(("in 90 s: %d pet models added, %d removed | now %d"):format(adds, gone, #pm:GetChildren()))
for i = math.max(1, #SAB.logAll - 30), #SAB.logAll do local l = SAB.logAll[i] if l:find("ADOPT") or l:find("FUSE") or l:find("WISH") then print(l) end end
