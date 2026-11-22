--id:1795370245559
local SAB = getgenv().SAB
local stats, orig = {}, {}
local function wrap(tbl, tname, fname)
    local f = tbl[fname]
    if type(f) ~= "function" then return end
    orig[#orig + 1] = { tbl, fname, f }
    local key = tname .. "." .. fname
    tbl[fname] = function(...)
        local t0, f0 = os.clock(), getgenv().FRAMES or 0
        local r = table.pack(f(...))
        local dt = os.clock() - t0
        if (getgenv().FRAMES or 0) - f0 > 1 then dt = 0 end -- it waited (yielded): not blocking
        local s = stats[key] or { n = 0, sum = 0, max = 0 }
        stats[key] = s
        s.n, s.sum, s.max = s.n + 1, s.sum + dt, math.max(s.max, dt)
        return table.unpack(r, 1, r.n)
    end
end
for _, x in ipairs({ { SAB.PF, "PF", { "tick", "lights", "quietPlots", "calmScan", "fxPatch", "hideStep", "rollFx" } },
    { SAB.TM, "TM", { "tick", "paint" } }, { SAB.IX, "IX", { "tick", "admPaint" } }, { SAB.FU, "FU", { "tick" } },
    { SAB.QX, "QX", { "tick" } }, { SAB.PX, "PX", { "live", "wishTick", "buyTick" } }, { SAB.HX, "HX", { "step", "list" } } }) do
    for _, fn in ipairs(x[3]) do wrap(x[1], x[2], fn) end
end
local RunS = game:GetService("RunService")
local spikes, dts = 0, {}
getgenv().FRAMES = 0
local c = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt getgenv().FRAMES = getgenv().FRAMES + 1 end)
task.wait(40)
c:Disconnect()
for _, o in ipairs(orig) do o[1][o[2]] = o[3] end
table.sort(dts) local sum, big = 0, 0 for _, d in ipairs(dts) do sum = sum + d if d > 0.1 then big = big + 1 end end
local out = { ("40 s: fps %.1f | max %.0f ms | >100ms %d"):format(#dts / sum, dts[#dts] * 1000, big) }
local L = {} for k, s in pairs(stats) do L[#L + 1] = { k, s } end table.sort(L, function(a, b) return a[2].sum > b[2].sum end)
for _, e in ipairs(L) do out[#out + 1] = ("%-16s calls %4d  total %6.1f ms  max %6.1f ms"):format(e[1], e[2].n, e[2].sum * 1000, e[2].max * 1000) end
print(table.concat(out, "\n"))
