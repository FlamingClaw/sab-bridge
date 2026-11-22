--id:1795359519539
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 165040 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 165040 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(12)
local SAB = getgenv().SAB
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
local RunS = game:GetService("RunService")
local function fps(t) local f, s0 = 0, os.clock() local c = RunS.RenderStepped:Connect(function() f = f + 1 end) task.wait(t) c:Disconnect() return math.floor(f / (os.clock() - s0) * 10) / 10 end
SAB.CFG.FpsCap = 0 pcall(setfpscap, 60)
task.wait(2)
print("before (uncapped):", fps(5))
if not SAB.CFG.Calm then tap(SAB.U.pfCalm) end
task.wait(2)
print("NO ANIMATIONS on:", fps(5), "| switched off", #SAB.PF.calmed)
SAB.U.cfgName.Text = "dotonbori sushi" tap(SAB.U.cfgSave) task.wait(1)
print("config:", SAB.U.cfgMsg.Text, "| autoload", SAB.S.autoload)
local n0 = #SAB.logAll
task.wait(180)
print("after 3 min: fps", fps(4), "| running", SAB.S.running, "| reason", SAB.S.reason)
for i = n0 + 1, #SAB.logAll do local l = SAB.logAll[i] if l:find("ROLL") or l:find("BOUGHT") or l:find("WAXED") or l:find("buy") or l:find("OPENED") or l:find("COLLECT") then print(" ", l) end end
