--id:1795365388838
local B = ...
local out = {}
local function p(...) local t = {} for i = 1, select("#", ...) do t[#t + 1] = tostring(select(i, ...)) end out[#out + 1] = table.concat(t, " ") end
local RunS = game:GetService("RunService")
local function measure(label, secs)
    local dts, fw, adds = {}, 0, 0
    local c1 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
    local c2 = workspace.DescendantAdded:Connect(function(d) adds = adds + 1 if d.Name == "FireworkEffect" then fw = fw + 1 end end)
    task.wait(secs)
    c1:Disconnect() c2:Disconnect()
    table.sort(dts)
    local sum, big = 0, 0 for _, d in ipairs(dts) do sum = sum + d if d > 0.1 then big = big + 1 end end
    p(("%s: avg fps %.1f | median %.0f ms | p95 %.0f ms | max %.0f ms | >100ms: %d | added %d | fireworks %d | busy: %s"):format(label, #dts / sum,
        dts[math.floor(#dts / 2)] * 1000, dts[math.floor(#dts * 0.95)] * 1000, dts[#dts] * 1000, big, adds, fw, tostring(getgenv().SAB.S.busyText)))
end
measure("before", 25)
-- 1. fireworks / confetti off
local ce = require(game:GetService("ReplicatedStorage").Packages.ClientEffects)
local okF = pcall(function() getgenv().CE_OLD = getgenv().CE_OLD or { f = ce.Fireworks.Play, c = ce.Confetti.Play } ce.Fireworks.Play = function() end
    ce.Confetti.Play = function() return { Pieces = {}, Destroyed = true, Destroy = function() end } end end)
p("fireworks patched", okF, "frozen?", table.isfrozen and table.isfrozen(ce.Fireworks))
-- 2. topping culler frozen, everything culled
local poll, retarget
for _, f in ipairs(getgc(false)) do
    if type(f) == "function" and islclosure(f) then
        local ok, s, nm = pcall(debug.info, f, "sn")
        if ok and type(s) == "string" and s:find("ToppingCullHandler", 1, true) then
            if nm == "poll" then poll = f elseif nm == "retarget" then retarget = f end
        end
    end
end
p("poll", poll ~= nil, "retarget", retarget ~= nil)
if poll and retarget then
    local ups = debug.getupvalues(retarget)
    local d = {} for i, v in ipairs(ups) do d[#d + 1] = i .. "=" .. typeof(v) .. ((type(v) == "function") and (":" .. tostring(debug.info(v, "n"))) or (type(v) == "number" and (":" .. v) or "")) end
    p("retarget ups: " .. table.concat(d, " "))
    if type(ups[3]) == "function" and debug.info(ups[3], "n") == "targetFor" then
        getgenv().TC_POLL = poll
        local okH, oldPoll = pcall(hookfunction, poll, function() end)
        getgenv().TC_OLD = okH and oldPoll or nil
        p("poll hooked", okH)
        debug.setupvalue(retarget, 1, -1000)
        local t0 = os.clock()
        retarget()
        p(("retarget took %.1f ms"):format((os.clock() - t0) * 1000))
    end
end
task.wait(3)
measure("after", 25)
B.post("fix1", table.concat(out, "\n"))
print(table.concat(out, "\n"))
