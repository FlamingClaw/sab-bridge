--id:1795034031883
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 134992 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 134992 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(8)
local SAB = getgenv().SAB
local HX, CFG = SAB.HX, SAB.CFG
print("running", SAB.S.running, "Teams", CFG.Teams, "Lite", CFG.Lite)
local list = HX.list()
print("helpable now:", #list)
for _, w in ipairs(list) do print("  ", w.p.Name, "station", w.st.Name, "left", SAB.TM.left(w.st)) end
local LP = game.Players.LocalPlayer
local p0 = LP.Character.HumanoidRootPart.Position
CFG.Help, CFG.HelpGuild = true, true
local n0 = #SAB.logAll
task.wait(45)
print("after 45 s:", HX.msg, "| helped", HX.n, "| distance from start", math.floor((LP.Character.HumanoidRootPart.Position - p0).Magnitude), "| home set", HX.home ~= nil)
for i = n0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
local left = HX.list()
print("still helpable:", #left)
for id, why in pairs(HX.skip) do if why ~= "helped" then print("  skipped", id, why) end end
