--id:1795364984530
local B = ...
local SAB = getgenv().SAB
local CFG, PF, S = SAB.CFG, SAB.PF, SAB.S
local out = {}
local function p(...) local t = {} for i = 1, select("#", ...) do t[#t + 1] = tostring(select(i, ...)) end out[#out + 1] = table.concat(t, " ") end
p("CFG Lite", CFG.Lite, "Calm", CFG.Calm, "HideBases", CFG.HideBases, "HideMine", CFG.HideMine, "HideHud", CFG.HideHud, "NoRender", CFG.NoRender, "FpsCap", CFG.FpsCap)
p("fps", PF.fps, "mem", PF.mem, "calmed", #PF.calmed, "config", S.config, "autoload", S.autoload)
pcall(function() local t = readfile("SAB/configs/" .. tostring(S.autoload) .. ".txt") for l in t:gmatch("[^\n]+") do if l:match("^B|") then out[#out+1] = "  cfg " .. l end end end)
-- per-frame connections by script
local RunS = game:GetService("RunService")
for _, nm in ipairs({ "RenderStepped", "Heartbeat", "Stepped", "PreRender", "PostSimulation", "PreSimulation", "PreAnimation" }) do
    local okS, sig = pcall(function() return RunS[nm] end)
    if okS and sig then
        local ok, cs = pcall(getconnections, sig)
        if ok and type(cs) == "table" then
            local by = {}
            for _, c in ipairs(cs) do
                local src = "?"
                pcall(function() local sc = getfenv(c.Function).script src = sc and sc:GetFullName() or "?" end)
                local en = true pcall(function() en = c.Enabled end)
                local k = src .. (en and "" or " [off]")
                by[k] = (by[k] or 0) + 1
            end
            local L = {} for k, n in pairs(by) do L[#L + 1] = ("%dx %s"):format(n, k) end table.sort(L)
            p("== " .. nm .. " (" .. #cs .. ")") for _, l in ipairs(L) do p("   " .. l) end
        end
    end
end
-- effects in the world
local cnt = { pe = 0, peOn = 0, bb = 0, bbOn = 0, light = 0, lightOn = 0, beam = 0, trail = 0, parts = 0, sg = 0 }
for _, d in ipairs(workspace:GetDescendants()) do
    if d:IsA("ParticleEmitter") then cnt.pe = cnt.pe + 1 if d.Enabled then cnt.peOn = cnt.peOn + 1 end
    elseif d:IsA("BillboardGui") then cnt.bb = cnt.bb + 1 if d.Enabled then cnt.bbOn = cnt.bbOn + 1 end
    elseif d:IsA("Light") then cnt.light = cnt.light + 1 if d.Enabled then cnt.lightOn = cnt.lightOn + 1 end
    elseif d:IsA("Beam") then cnt.beam = cnt.beam + 1
    elseif d:IsA("Trail") then cnt.trail = cnt.trail + 1
    elseif d:IsA("SurfaceGui") then cnt.sg = cnt.sg + 1
    elseif d:IsA("BasePart") then cnt.parts = cnt.parts + 1 end
end
local L = {} for k, v in pairs(cnt) do L[#L + 1] = k .. "=" .. v end table.sort(L) p("world: " .. table.concat(L, " "))
local Lt = game:GetService("Lighting")
local pe = {} for _, e in ipairs(Lt:GetChildren()) do pe[#pe + 1] = e.ClassName .. ":" .. e.Name .. (e:IsA("PostEffect") and (e.Enabled and "+" or "-") or "") end
p("lighting: shadows", Lt.GlobalShadows, "tech", tostring(Lt.Technology), table.concat(pe, " "))
p("quality", tostring(settings().Rendering.QualityLevel), "savedQ", pcall(function() return UserSettings().GameSettings.SavedQualityLevel end) and tostring(UserSettings().GameSettings.SavedQualityLevel))
-- what appears over 25 s (roll effects etc.)
local added, addedG, cam = {}, {}, {}
local function key(d) local par = d.Parent local pn = par and par.Name or "?" return d.ClassName .. " " .. d.Name .. " in " .. pn end
local c1 = workspace.DescendantAdded:Connect(function(d) if d:IsA("ParticleEmitter") or d:IsA("Attachment") or d:IsA("Model") or d:IsA("BasePart") or d:IsA("Beam") or d:IsA("Light") or d:IsA("Sound") or d:IsA("BillboardGui") then local k = key(d) added[k] = (added[k] or 0) + 1 end end)
local pg = game.Players.LocalPlayer.PlayerGui
local c2 = pg.DescendantAdded:Connect(function(d)
    if d:IsDescendantOf(pg:FindFirstChild("SABFarmGui") or game) or d:IsDescendantOf(pg:FindFirstChild("SABToggle") or game) then return end
    local root = d:FindFirstAncestorWhichIsA("ScreenGui") local k = (root and root.Name or "?") .. " / " .. d.ClassName .. " " .. d.Name
    addedG[k] = (addedG[k] or 0) + 1 end)
-- frame times meanwhile
local dts, t0 = {}, os.clock()
local c3 = RunS.Heartbeat:Connect(function(dt) dts[#dts + 1] = dt end)
task.wait(25)
c1:Disconnect() c2:Disconnect() c3:Disconnect()
table.sort(dts)
local sum = 0 for _, d in ipairs(dts) do sum = sum + d end
local big = 0 for _, d in ipairs(dts) do if d > 0.1 then big = big + 1 end end
p(("frames %d in 25s: avg fps %.1f | median dt %.0f ms | p95 %.0f ms | max %.0f ms | frames >100ms: %d"):format(#dts, #dts / sum, dts[math.floor(#dts / 2)] * 1000, dts[math.floor(#dts * 0.95)] * 1000, dts[#dts] * 1000, big))
local A = {} for k, n in pairs(added) do A[#A + 1] = ("%4d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
p("== workspace added (25s)") for i = 1, math.min(40, #A) do p(A[i]) end
local G = {} for k, n in pairs(addedG) do G[#G + 1] = ("%4d %s"):format(n, k) end table.sort(G, function(a, b) return a > b end)
p("== playergui added (25s)") for i = 1, math.min(40, #G) do p(G[i]) end
local cc = {} for _, d in ipairs(workspace.CurrentCamera:GetChildren()) do cc[#cc + 1] = d.ClassName .. ":" .. d.Name end
p("camera children:", table.concat(cc, " "))
local ps = {} for _, d in ipairs(game.Players.LocalPlayer.PlayerScripts:GetDescendants()) do if d:IsA("LocalScript") or d:IsA("ModuleScript") then ps[#ps + 1] = d.Name end end
p("playerscripts:", table.concat(ps, " "))
B.post("perf", table.concat(out, "\n"))
print("posted", #out)
