--id:1795171514728
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 149297 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 149297 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(10)
local SAB = getgenv().SAB
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
local function count() local n, mine = 0, 0 for d in pairs(SAB.PF.unseen) do n = n + 1 if SAB.S.plot and d:IsDescendantOf(SAB.S.plot) then mine = mine + 1 end end return n, mine end
print("loaded | mode", SAB.PF.basesMode(), SAB.U.pfBases.Text, "| hidden", count())
tap(SAB.U.pfBases) task.wait(10)
print("tap ->", SAB.U.pfBases.Text, "| hidden total/yours", count(), "| running", SAB.S.running)
tap(SAB.U.pfBases) task.wait(3)
print("tap ->", SAB.U.pfBases.Text, "| hidden", count())
tap(SAB.U.pfBases) task.wait(10)
print("tap ->", SAB.U.pfBases.Text, "| hidden total/yours", count())
SAB.U.cfgName.Text = "apple pie" tap(SAB.U.cfgSave)
print("config:", SAB.U.cfgMsg.Text, "| HideBases", SAB.CFG.HideBases, "HideMine", SAB.CFG.HideMine, "| helpable now", #SAB.HX.list())
