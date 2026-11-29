--id:1795962279888
--to:FlamedYou2
local SAB = getgenv().SAB
local PF = SAB.PF
local St = game:GetService("Stats")
PF.quiet = PF.quiet or {}
local off = 0
local function quiet(sig)
  local ok, list = pcall(getconnections, sig)
  for _, c in ipairs(ok and list or {}) do
    local src = "" pcall(function() src = debug.info(c.Function, "s") end)
    local fn = c.Function
    if fn and type(src) == "string" and src:find("LocalToppingsHandler", 1, true) and not PF.quiet[fn] then
      if pcall(function() c:Disable() end) then PF.quiet[fn] = c off = off + 1 end
    end
  end
end
local ws = SAB.S.plot:FindFirstChild("WaxStations")
quiet(ws.DescendantAdded)
local m0 = math.floor(St:GetTotalMemoryUsageMb())
local p0 = #workspace.Plots:GetDescendants()
local n = 0
for _, d in ipairs(workspace.Plots:GetDescendants()) do
  if d.Name == "Toppings" and d:IsA("Model") and d.Parent and d.Parent.Name ~= "Proxy" and #d:GetDescendants() > 60 then
    pcall(function() d:Destroy() end) n = n + 1
  end
end
task.wait(10)
pcall(collectgarbage, "collect")
local back = 0
for _, d in ipairs(workspace.Plots:GetDescendants()) do if d.Name == "Toppings" and d:IsA("Model") and d.Parent and d.Parent.Name ~= "Proxy" and #d:GetDescendants() > 60 then back = back + 1 end end
print(B.me, "ws listeners off", off, "| full toppings removed", n, "| back after 10 s", back, "| plot parts", p0, "->", #workspace.Plots:GetDescendants(), "| mem", m0, "->", math.floor(St:GetTotalMemoryUsageMb()))
