--id:1795960067784
--to:FlamedYou2
local SAB = getgenv().SAB
local PF = SAB.PF
local St = game:GetService("Stats")
local p = SAB.S.plot
local ws = p:FindFirstChild("WaxStations")
local off = 0
local ok, list = pcall(getconnections, ws.DescendantAdded)
for _, c in ipairs(ok and list or {}) do
  local src = "" pcall(function() src = debug.info(c.Function, "s") end)
  local fn = c.Function
  if fn and type(src) == "string" and src:find("LocalToppingsHandler", 1, true) and not PF.quiet[fn] then
    if pcall(function() c:Disable() end) then PF.quiet[fn] = c off = off + 1 end
  end
end
local before = #workspace.Plots:GetDescendants()
local n = 0
for _, d in ipairs(workspace.Plots:GetDescendants()) do
  if d.Name == "Toppings" and d:IsA("Model") and d.Parent then pcall(function() d:Destroy() end) n = n + 1 end
end
task.wait(8)
pcall(collectgarbage, "collect")
print(B.me, "ws listeners off", off, "| toppings removed", n, "| plot parts", before, "->", #workspace.Plots:GetDescendants(), "| mem", math.floor(St:GetTotalMemoryUsageMb()))
