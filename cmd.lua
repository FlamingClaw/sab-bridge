--id:1794967627168
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 129983 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 129983 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(10)
local SAB = getgenv().SAB
local FU, PX, TM, CFG = SAB.FU, SAB.PX, SAB.TM, SAB.CFG
print("running", SAB.S.running, "| Teams", CFG.Teams, "AutoBuild", CFG.AutoBuild, "Lite", CFG.Lite, "| normal/full/glaze/wax:", CFG.TeamNormal, CFG.TeamFull, CFG.TeamGlaze, CFG.TeamWax)
print("TM:", TM.msg)
local t = PX.srv()
for _, w in ipairs(TM.list or {}) do print(("  st %-3s %s  sure=%s long=%s"):format(w.st.Name, TM.clock(w.ends - t), tostring(w.sure), tostring(w.long))) end
local r = TM.speedRatio(CFG.TeamGlaze)
print("speed now", table.concat(TM.speedNow(), "/"), "glaze ratio", r[1], r[2], "full team speed", table.concat(TM.speedOf(CFG.TeamFull) or {}, "/"))
local d = PX.data()
local function nm(id) for _, p in ipairs(d.pets) do if tostring(p.id) == id then return PX.nice(p.name, p.variant) end end return "?" end
local plan = FU.plan()
print("changes the optimizer would make:", #plan)
for _, ch in ipairs(plan) do local n = {} for _, id in ipairs(ch.ids) do n[#n+1] = nm(id) end print("  " .. ch.team .. " (" .. ch.role .. ", +" .. string.format("%.4f", ch.gain) .. "): " .. table.concat(n, ", ")) end
print("build msg:", FU.buildMsg)
task.wait(45)
d = PX.data()
print("after 45 s - build msg:", FU.buildMsg, "| builds", FU.builds, "| TM:", TM.msg)
for _, t in ipairs(d.teams) do local n = {} for _, id in ipairs(t.pets) do n[#n+1] = nm(tostring(id)) end print("now " .. t.name .. ": " .. table.concat(n, ", ")) end
print("full team speed", table.concat(TM.speedOf(CFG.TeamFull) or {}, "/"))
local L = {} for i = math.max(1, #SAB.logAll - 12), #SAB.logAll do L[#L+1] = tostring(SAB.logAll[i]) end print(table.concat(L, "\n"))
