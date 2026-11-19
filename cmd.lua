--id:1795073128537
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 144914 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 144914 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(20)
local SAB = getgenv().SAB
local CFG, QX = SAB.CFG, SAB.QX
print("running", SAB.S.running, "| Quests", CFG.Quests, "Campfire", CFG.Campfire, "Ghost", CFG.Ghost, "Help", CFG.Help)
print("quests:", QX.msg, "| pull left", QX.pullLeft, "collect left", QX.collectLeft, "| events", #QX.events, "| AutoRoll on", game.Players.LocalPlayer:GetAttribute("AutoRollOn"))
print("camp:", SAB.CF.msg)
local n0 = #SAB.logAll
task.wait(25)
for i = n0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
SAB.U.cfgName.Text = "apple pie"
tap(SAB.U.cfgSave)
print("config:", SAB.U.cfgMsg.Text)
