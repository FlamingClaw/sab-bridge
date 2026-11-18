--id:1795034167348
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 135122 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 135122 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(8)
local SAB = getgenv().SAB
local HX, CFG, U = SAB.HX, SAB.CFG, SAB.U
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
if not CFG.Help then tap(U.helpT) end
if not CFG.HelpGuild then tap(U.helpGT) end
U.cfgName.Text = "apple pie"
tap(U.cfgSave)
print("config:", U.cfgMsg.Text, "| Help", CFG.Help, "HelpGuild", CFG.HelpGuild, "| autoload", SAB.S.autoload)
local n0 = #SAB.logAll
task.wait(60)
print("after 60 s:", HX.msg, "| paced waits", HX.waits or 0)
for i = n0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
for id, why in pairs(HX.skip) do if why ~= "helped" then print("  skipped", id, why) end end
local f = readfile and isfile and isfile("SAB/configs/apple pie.txt") and readfile("SAB/configs/apple pie.txt")
print("saved file has Help:", f and (f:find("B|Help|1", 1, true) ~= nil) or "?", "HelpGuild:", f and (f:find("B|HelpGuild|1", 1, true) ~= nil) or "?")
