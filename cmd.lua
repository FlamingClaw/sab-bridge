--id:1795402861808
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 197663 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 197663 then print("old build still served", #src) return end
loadstring(src)()
task.wait(25)
local SAB = getgenv().SAB
local q = 0 for _ in pairs(SAB.PF.quiet) do q = q + 1 end
print("alive", SAB.S.alive, "running", SAB.S.running, "uiErrs", SAB.S.uiErrs, "quiet conns", q, "boards out", workspace:FindFirstChild("Leaderboards") == nil, "culler frozen", SAB.PF.tc and SAB.PF.tc.old ~= nil)
task.wait(15)
print("dropped", SAB.PF.dropped, "queue", #SAB.PF.dropQ - SAB.PF.dropI + 1, "workspace", #workspace:GetDescendants(), "mem", game:GetService("Stats"):GetTotalMemoryUsageMb())
local FU = SAB.FU
local plan
for _ = 1, 60 do plan = FU.dream() if plan then break end task.wait(1) end
for _, t in ipairs(FU.dreamTeams or {}) do print(t.team .. ": " .. table.concat(t.names, ", ")) end
-- the pet settings: BUY + WISH every planned pet, fusing on AUTO; nothing else
local P = {}
for name in pairs(plan) do P[name] = { b = true, w = true } end
SAB.CFG.Pets = P
SAB.CFG.PetBuy, SAB.CFG.PetWish, SAB.CFG.AutoFuse, SAB.CFG.AutoBuild, SAB.CFG.Teams = true, true, true, true, true
if SAB.PX.built then pcall(SAB.PX.paintAll) end
SAB.U.cfgName.Text = SAB.S.autoload
for _, c in ipairs(getconnections(SAB.U.cfgSave.MouseButton1Click)) do c:Fire() end
task.wait(1)
local ok, t = pcall(readfile, "SAB/configs/" .. SAB.S.autoload .. ".txt")
local lines = {} for l in (t or ""):gmatch("[^\n]+") do if l:sub(1, 2) == "P|" then lines[#lines + 1] = l:sub(3) end end
print("saved", SAB.U.cfgMsg.Text, "| pets:", table.concat(lines, " "))
local d = SAB.PX.data()
for name in pairs(plan) do print("  " .. name, FU.status(name, d)) end
