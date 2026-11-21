--id:1795284516675
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 161467 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 161467 then print("GitHub still serves the old build", #src) return end
local old = getgenv().SAB
print("before: config", old and old.S.config, "Best", old and old.CFG.Best, "running", old and old.S.running)
loadstring(src)()
task.wait(15)
local SAB = getgenv().SAB
print(SAB.U.ixT.Text, "|", SAB.U.bestT.Text, "|", SAB.U.bcT.Text, "|", SAB.U.shT.Text, "| config", SAB.S.config)
print("status:", SAB.IX.msg)
print("rules:", game.Players.LocalPlayer:GetAttribute("AutoRollRules"), "| AR on", SAB.AR.isOn())
local free, total = 0, 0
for _, st in ipairs(SAB.S.plot.WaxStations:GetChildren()) do local pp = st:FindFirstChild("SquishyPlaceHolder") pp = pp and pp:FindFirstChild("PlacePrompt") if pp then total = total + 1 if pp.Enabled then free = free + 1 end end end
print("stations", total, "free", free, "| reason", SAB.S.reason)
local st = SAB.RS and nil
local aac = require(game.ReplicatedStorage.AdminAbuseClient)
local ok, s = pcall(function() return aac:GetState() end)
print("admin state", ok and B.ser(s, 2) or s, "| now", workspace:GetServerTimeNow())
print("log:", table.concat(SAB.logAll, "\n", math.max(1, #SAB.logAll - 8)))
