--id:1795255510786
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 161343 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 161343 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(12)
local SAB = getgenv().SAB
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
local guard = 0
while SAB.CFG.Best ~= 4 and guard < 6 do tap(SAB.U.bestT) guard = guard + 1 end
task.wait(10)
print(SAB.U.ixT.Text, "|", SAB.U.bestT.Text, "|", SAB.U.bcT.Text, "|", SAB.U.shT.Text)
print("status:", SAB.IX.msg, "| stack full", SAB.IX.stackFull, "weakest", SAB.IX.stackMin)
print("rules:", game.Players.LocalPlayer:GetAttribute("AutoRollRules"))
SAB.U.cfgName.Text = "apple pie" tap(SAB.U.cfgSave)
task.wait(1)
local raw = readfile("SAB/configs/apple pie.txt")
print("config:", SAB.U.cfgMsg.Text, "| saved Best line:", raw:match("N|Best|%d"), raw:match("B|AutoIndex|%d"), raw:match("B|BestCrate|%d"), raw:match("B|Shower|%d"))
print("autoload:", SAB.S.autoload, "| running", SAB.S.running, "| reason", SAB.S.reason)
