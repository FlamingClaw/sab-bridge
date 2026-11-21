--id:1795290111925
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 161470 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 161470 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(14)
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
SAB.CFG.CrateTicks.picniccrate = nil -- every Picnic butter is now weaker than your stack: its crate only gets sold
task.wait(8)
print(SAB.U.ixT.Text, "|", SAB.U.bestT.Text, "|", SAB.U.bcT.Text, "|", SAB.U.shT.Text)
print("status:", SAB.IX.msg)
print("rules:", LP:GetAttribute("AutoRollRules"))
SAB.U.cfgName.Text = "apple pie" tap(SAB.U.cfgSave)
print("config:", SAB.U.cfgMsg.Text, "| running", SAB.S.running)
local free = 0 for _, s2 in ipairs(SAB.S.plot.WaxStations:GetChildren()) do local pp = s2:FindFirstChild("SquishyPlaceHolder") pp = pp and pp:FindFirstChild("PlacePrompt") if pp and pp.Enabled then free = free + 1 end end
local w = {} for _, x in ipairs(SAB.TM.waxes()) do w[x.name] = (w[x.name] or 0) + 1 end
local ws = {} for n, c in pairs(w) do ws[#ws + 1] = n .. " x" .. c end
print("free stations", free, "| waxing:", table.concat(ws, ", "))
local okT, rb = pcall(SAB.FU.rebuild) print("team rebuild", okT, rb, SAB.FU.buildMsg)
print(table.concat(SAB.logAll, "\n", math.max(1, #SAB.logAll - 10)))
