--id:1795403437653
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 198861 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 198861 then print("old build still served", #src) return end
loadstring(src)()
task.wait(25)
local SAB = getgenv().SAB
local q = 0 for _ in pairs(SAB.PF.quiet) do q = q + 1 end
print("alive", SAB.S.alive, "running", SAB.S.running, "uiErrs", SAB.S.uiErrs, "quiet conns", q, "boards out", workspace:FindFirstChild("Leaderboards") == nil, "culler frozen", SAB.PF.tc and SAB.PF.tc.old ~= nil)
task.wait(15)
print("dropped", SAB.PF.dropped, "queue", #SAB.PF.dropQ - SAB.PF.dropI + 1, "workspace", #workspace:GetDescendants(), "mem", game:GetService("Stats"):GetTotalMemoryUsageMb())
local plr = game.Players.LocalPlayer
print("weather", game:GetService("ReplicatedStorage"):GetAttribute("CurrentWeather"), "seats", workspace:FindFirstChild("NightSeats") and #workspace.NightSeats:GetChildren())
print("seated", SAB.CF.seat() ~= nil, plr:GetAttribute("SitServiceSeated"), "boost", plr:GetAttribute("CampfireBoost"), "| CF", SAB.CF.msg, "| reason", SAB.S.reason)
for i = math.max(1, #SAB.logAll - 10), #SAB.logAll do print(SAB.logAll[i]) end
