--id:1794964187442
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 113622 then break end task.wait(15) until os.clock() - t0 > 400
print("served", #src, "after", math.floor(os.clock() - t0), "s")
if #src ~= 113622 then return end
loadstring(src)()
task.wait(6)
local SAB = getgenv().SAB
local C = SAB.CFG
C.Teams, C.TeamNormal, C.TeamFull, C.TeamGlaze, C.TeamWax, C.GlazeLead = true, "farm", "full", "glaze", "wax", 45
pcall(SAB.TM.paint)
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
SAB.U.cfgName.Text = SAB.S.config ~= "" and SAB.S.config or "apple pie"
tap(SAB.U.cfgSave)
task.wait(1)
local raw = readfile("SAB/configs/" .. SAB.U.cfgName.Text .. ".txt")
print("saved config:", SAB.U.cfgName.Text, "| has teams:", raw:find("S|TeamFull|full", 1, true) ~= nil, "| autoload:", readfile("SAB/autoload.txt"))
task.wait(4)
print("running", SAB.S.running, "| teams:", SAB.TM.msg)
print(SAB.U.log.Text)
