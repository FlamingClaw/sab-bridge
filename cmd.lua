--id:1798114259602
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
local RunS = game:GetService("RunService")
local St = game:GetService("Stats")
local LP = game.Players.LocalPlayer
local r, h, t0, worst, last = 0, 0, os.clock(), 0, os.clock()
local over50, over100, over200 = 0, 0, 0
local c1 = RunS.RenderStepped:Connect(function() r = r + 1 local n = os.clock() local d = n - last last = n
  if d > worst then worst = d end if d > .1 then over100 = over100 + 1 end if d > .2 then over200 = over200 + 1 end end)
local c2 = RunS.Heartbeat:Connect(function() h = h + 1 end)
local function g(n) local ok, v = pcall(function() return St[n] end) return ok and (type(v) == "number" and math.floor(v * 100 + .5) / 100 or tostring(v)) or "?" end
local ft, dr = {}, {}
for i = 1, 20 do task.wait(0.5) ft[#ft + 1] = tonumber(g("FrameTime")) or 0 dr[#dr+1] = tonumber(g("HeartbeatTime")) or 0 end
local dt = os.clock() - t0
c1:Disconnect() c2:Disconnect()
print(B.me, os.date("!%H:%M:%S"), ("render %.1f heart %.1f worst %.0f ms >100ms %d >200ms %d in %.1fs"):format(r / dt, h / dt, worst * 1000, over100, over200, dt))
local L = {}
for _, n in ipairs({ "FrameTime", "HeartbeatTime", "HeartbeatTimeMs", "RenderCPUFrameTime", "RenderGPUFrameTime", "PhysicsStepTime", "PhysicsStepTimeMs", "SceneDrawcallCount", "SceneTriangleCount", "InstanceCount", "PrimitivesCount", "MovingPrimitivesCount", "ContactsCount", "DataReceiveKbps", "DataSendKbps", "PhysicsReceiveKbps", "PhysicsSendKbps" }) do L[#L + 1] = n .. "=" .. tostring(g(n)) end
print(table.concat(L, " "))
local tags = {}
for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
  local ok, v = pcall(function() return St:GetMemoryUsageMbForTag(t) end)
  if ok and v and v > 5 then tags[#tags + 1] = { t.Name, v } end
end
table.sort(tags, function(a, b) return a[2] > b[2] end)
for i, t in ipairs(tags) do tags[i] = t[1] .. "=" .. math.floor(t[2]) end
print("mem total", math.floor(St:GetTotalMemoryUsageMb()), "luaKB", math.floor(collectgarbage("count")), table.concat(tags, " "))
local q = "?" pcall(function() q = tostring(settings().Rendering.QualityLevel) end)
local sq = "?" pcall(function() sq = tostring(UserSettings():GetService("UserGameSettings").SavedQualityLevel) end)
local cam = workspace.CurrentCamera
local af = "?" pcall(function() af = tostring(isrbxactive and isrbxactive()) end)
print("quality", q, sq, "viewport", tostring(cam and cam.ViewportSize), "active", af, "fpscap", tostring(getfpscap and getfpscap()), "GraphicsLow", tostring(LP:GetAttribute("GraphicsLow")), "Potato", tostring(LP:GetAttribute("GraphicsPotato")), "saved", tostring(LP:GetAttribute("SavedSettings")))
if SAB then
  local C = SAB.CFG
  print("CFG Lite", C.Lite, "Calm", C.Calm, "NoRender", C.NoRender, "HideHud", C.HideHud, "HideBases", C.HideBases, "HideMine", C.HideMine, "Fps", C.FpsCap, "Ghost", C.Ghost, "| calmed", #SAB.PF.calmed, "tops", tostring(SAB.PF.tc and SAB.PF.tc.old ~= nil), "reel", (next(SAB.PF.reel) ~= nil), "wk", SAB.PF.wkOld ~= nil, "hold", SAB.PF.hold ~= nil, "| logs", #(SAB.logAll or {}), "uihidden", SAB.S.hidden)
  local nb, nf, nu = 0, 0, 0 for _ in pairs(SAB.PF.bb) do nb = nb + 1 end for _ in pairs(SAB.PF.fx) do nf = nf + 1 end for _ in pairs(SAB.PF.unseen) do nu = nu + 1 end
  print("PF.bb", nb, "PF.fx", nf, "PF.unseen", nu, "hideQ", #SAB.PF.hideQ - SAB.PF.hideI + 1)
end
if T then local ns = 0 for _ in pairs(T.strip.snd) do ns = ns + 1 end print("team v", T.version, "strip on", T.strip.on, "sounds seen", ns, "log", #T.log, "step", T.stepName, "teams loaded", tostring(G.SAB_TEAM_N), "bootAt", tostring(G.SAB_ALT_BOOT), "now", os.time(), "uptime", math.floor(workspace.DistributedGameTime)) end
-- frame connections by script
local function src(c) local s, ln = "?", 0 pcall(function() s, ln = debug.info(c.Function, "sl") end) s = tostring(s):gsub("^Players%.[^.]+%.PlayerScripts%.LocalScript%.", "") return s:sub(-46) .. ":" .. tostring(ln) end
for _, nm in ipairs({ "RenderStepped", "PreRender", "Heartbeat", "PostSimulation", "Stepped", "PreSimulation", "PreAnimation" }) do
  local ok, cs = pcall(getconnections, RunS[nm])
  local on, off = {}, {}
  for _, c in ipairs(ok and cs or {}) do local k = src(c) local tb = c.Enabled == false and off or on tb[k] = (tb[k] or 0) + 1 end
  local function j(t) local o = {} for k, n in pairs(t) do o[#o + 1] = k .. (n > 1 and "x" .. n or "") end table.sort(o) return table.concat(o, ", ") end
  B.post("conn_" .. nm, "ON: " .. j(on) .. "\nOFF: " .. j(off))
  print(nm, ok and #cs or "err")
end
print("wsadded", #getconnections(workspace.DescendantAdded))
