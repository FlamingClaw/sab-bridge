--id:1795255381688
local SAB = getgenv().SAB
local C = SAB.CFG
local keys = {}
for k, v in pairs(C) do if type(v) ~= "table" then keys[#keys + 1] = k .. "=" .. tostring(v) end end
table.sort(keys) print(table.concat(keys, " "))
print("autoload:", SAB.S.autoload, "| config:", SAB.S.config)
local free, total = 0, 0
local ws = SAB.S.plot.WaxStations
for _, st in ipairs(ws:GetChildren()) do local pp = st:FindFirstChild("SquishyPlaceHolder") pp = pp and pp:FindFirstChild("PlacePrompt") if pp then total = total + 1 if pp.Enabled then free = free + 1 end end end
print("stations", total, "free", free)
local n, g, cnt, cap = SAB.TM.glazeCount() print("stack", cnt, "/", cap, "glazed", n)
print("teams:", C.TeamNormal, C.TeamFull, C.TeamGlaze, C.TeamWax, "| lead", C.GlazeLead)
print("fps", math.floor(SAB.PF.fps), "mem", SAB.PF.mem, "peak", SAB.PF.memPeak)
print("help:", SAB.HX.msg, "| camp:", SAB.CF.msg, "| quests:", SAB.QX.msg)
print("reason:", SAB.S.reason)
