--id:1795369644753
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 187559 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 187559 then print("old build still served", #src) return end
loadstring(src)()
task.wait(25)
local SAB = getgenv().SAB
local q = 0 for _ in pairs(SAB.PF.quiet) do q = q + 1 end
print("alive", SAB.S.alive, "running", SAB.S.running, "uiErrs", SAB.S.uiErrs, "quiet conns", q, "boards out", workspace:FindFirstChild("Leaderboards") == nil, "culler frozen", SAB.PF.tc and SAB.PF.tc.old ~= nil)
task.wait(15)
print("dropped", SAB.PF.dropped, "queue", #SAB.PF.dropQ - SAB.PF.dropI + 1, "workspace", #workspace:GetDescendants(), "mem", game:GetService("Stats"):GetTotalMemoryUsageMb())
SAB.U.pfMem.Text = "1250"
for _, c in ipairs(getconnections(SAB.U.pfMemSet.MouseButton1Click)) do c:Fire() end
task.wait(0.5)
SAB.U.cfgName.Text = SAB.S.autoload or "dotonbori sushi"
for _, c in ipairs(getconnections(SAB.U.cfgSave.MouseButton1Click)) do c:Fire() end
task.wait(1)
print("MemLimit", SAB.CFG.MemLimit, "|", SAB.U.cfgMsg.Text)
local ok, t = pcall(readfile, "SAB/configs/" .. SAB.S.autoload .. ".txt")
print("saved:", ok and t:match("N|MemLimit|%d+"))
