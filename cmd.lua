--id:1795255030230
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 160251 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 160251 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(15)
local SAB = getgenv().SAB
local IX = SAB.IX
print("running", SAB.S.running, "| config", SAB.S.config, "| teams", SAB.CFG.Teams, "glaze team", SAB.CFG.TeamGlaze, "| autoroll", SAB.CFG.AutoRoll, "game on", SAB.AR.isOn())
print("targets", table.concat(SAB.U.tgt.Text and { SAB.U.tgt.Text } or {}, ""), "| crates ticked:", (function() local t = {} for k in pairs(SAB.CFG.CrateTicks) do t[#t + 1] = k end return table.concat(t, ",") end)())
print("rules now:", game.Players.LocalPlayer:GetAttribute("AutoRollRules"))
print("index msg:", IX.msg)
local miss, wax = {}, {}
if IX.disc then for k in pairs(IX.roll) do if not IX.disc[k] then if IX.waxing[k] then wax[#wax + 1] = k else miss[#miss + 1] = k end end end end
print("not in index:", #miss, table.concat(miss, ","), "| waxing:", table.concat(wax, ","))
local n = 0 for _ in pairs(IX.disc or {}) do n = n + 1 end print("discovered", n)
print("best order:", IX.order[1] and IX.order[1].k, IX.order[2] and IX.order[2].k, "| best crate", IX.bestCrateName)
local free, total = 0, 0
for _, w in ipairs(SAB.TM.waxes()) do total = total + 1 end
print("running waxes", total, "| stations attr", game.Players.LocalPlayer:GetAttribute("WaxStations"))
for i, w in ipairs(SAB.TM.waxes()) do if i <= 20 then print("  st", w.st.Name, w.name, "ends in", math.floor(w.ends - workspace:GetServerTimeNow())) end end
print("log:", table.concat(SAB.logAll, "\n", math.max(1, #SAB.logAll - 10)))
