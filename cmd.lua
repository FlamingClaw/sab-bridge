--id:1794962661950
local B = ...
local RunS = game:GetService("RunService")
local LP = game.Players.LocalPlayer
local function fps(secs)
  local f, t0 = 0, os.clock()
  local c = RunS.RenderStepped:Connect(function() f = f + 1 end)
  task.wait(secs or 4)
  c:Disconnect()
  return f / (os.clock() - t0)
end
print(string.format("baseline: %.1f fps", fps()))
-- 1. billboards
local bb = {}
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BillboardGui") and d.Enabled then bb[#bb+1] = d d.Enabled = false end end
print(string.format("billboards off (%d): %.1f fps", #bb, fps()))
for _, d in ipairs(bb) do d.Enabled = true end
-- 2. toppings + butter meshes on my plot made invisible locally
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local hid = {}
for _, d in ipairs(plot:GetDescendants()) do
  if d:IsA("BasePart") and d:FindFirstAncestor("Toppings") then hid[#hid+1] = d d.LocalTransparencyModifier = 1 end
end
print(string.format("my toppings hidden (%d parts): %.1f fps", #hid, fps()))
for _, d in ipairs(hid) do d.LocalTransparencyModifier = 0 end
-- 3. other plots hidden
local hid2 = {}
for _, p in ipairs(workspace.Plots:GetChildren()) do
  if p ~= plot then for _, d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then hid2[#hid2+1] = d d.LocalTransparencyModifier = 1 end end end
end
print(string.format("other plots hidden (%d parts): %.1f fps", #hid2, fps()))
for _, d in ipairs(hid2) do d.LocalTransparencyModifier = 0 end
-- 4. all 3d off
RunS:Set3dRenderingEnabled(false)
print(string.format("3D rendering off: %.1f fps", fps()))
RunS:Set3dRenderingEnabled(true)
print(string.format("restored: %.1f fps", fps()))
print("fps cap now:", pcall(getfpscap))
