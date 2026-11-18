--id:1794962608355
local B = ...
local RunS = game:GetService("RunService")
local Stats = game:GetService("Stats")
-- fps over 5 s
local frames, t0 = 0, os.clock()
local c = RunS.RenderStepped:Connect(function() frames = frames + 1 end)
task.wait(5)
c:Disconnect()
print(string.format("fps %.1f  memory %.0f MB  physicsFPS %.1f", frames / (os.clock() - t0), Stats:GetTotalMemoryUsageMb(), workspace:GetRealPhysicsFPS()))
local ok, mt = pcall(function() local t = {} for _, k in ipairs({"Instances","Script","LuaHeap","Graphics","GraphicsTexture","GraphicsMeshParts","PhysicsCollision","Animation","Gui","Sounds","Navigation","GeometryCSG","TerrainVoxels"}) do local okk, v = pcall(function() return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[k]) end) t[#t+1] = k .. "=" .. (okk and string.format("%.0f", v) or "?") end return table.concat(t, " ") end)
print("mem tags:", ok and mt or mt)
local counts, total = {}, 0
for _, d in ipairs(workspace:GetDescendants()) do
  total = total + 1
  local cn = d.ClassName
  counts[cn] = (counts[cn] or 0) + 1
end
local arr = {} for k, v in pairs(counts) do arr[#arr+1] = {k, v} end
table.sort(arr, function(a, b) return a[2] > b[2] end)
local t = {} for i = 1, math.min(22, #arr) do t[#t+1] = arr[i][1] .. "=" .. arr[i][2] end
print("workspace instances:", total, table.concat(t, " "))
-- per plot weight
for _, p in ipairs(workspace.Plots:GetChildren()) do
  local n, parts, pe = 0, 0, 0
  for _, d in ipairs(p:GetDescendants()) do n = n + 1 if d:IsA("BasePart") then parts = parts + 1 end if d:IsA("ParticleEmitter") then pe = pe + 1 end end
  print("plot", p.Name, "desc", n, "parts", parts, "particles", pe)
end
print("players:", #game.Players:GetPlayers())
local L = game.Lighting
print("lighting:", L.GlobalShadows, L.Technology, L.FogEnd, "children:", (function() local o = {} for _, ch in ipairs(L:GetChildren()) do o[#o+1] = ch.ClassName .. ":" .. ch.Name .. (ch:IsA("PostEffect") and (" en=" .. tostring(ch.Enabled)) or "") end return table.concat(o, ", ") end)())
local ok2, q = pcall(function() return settings().Rendering.QualityLevel end)
local ok3, uq = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel end)
print("quality:", ok2 and tostring(q) or q, ok3 and tostring(uq) or uq)
print("executor perf fns:", type(setfpscap), type(getfpscap), type(set_fps_cap))
print("saved settings:", game.Players.LocalPlayer:GetAttribute("SavedSettings"), "GraphicsLow", game.Players.LocalPlayer:GetAttribute("GraphicsLow"))
print("terrain:", workspace.Terrain.Decoration, workspace.Terrain.WaterWaveSize, "streaming", workspace.StreamingEnabled)
