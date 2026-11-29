--id:1795959947027
--to:FlamedYou2
local SAB = getgenv().SAB
local PF = SAB.PF
local St = game:GetService("Stats")
local ss = SAB.S.plot:FindFirstChild("SquishyStack")
local off = 0
local function quiet(sig)
  local ok, list = pcall(getconnections, sig)
  for _, c in ipairs(ok and list or {}) do
    local src = ""
    pcall(function() src = debug.info(c.Function, "s") end)
    local fn = c.Function
    if fn and type(src) == "string" and src:find("LocalToppingsHandler", 1, true) and not PF.quiet[fn] then
      if pcall(function() c:Disable() end) then PF.quiet[fn] = c off = off + 1 end
    end
  end
end
quiet(ss.ChildAdded)
for _, e in ipairs(ss:GetChildren()) do quiet(e.ChildRemoved) quiet(e.ChildAdded) end
local n = 0
for _, e in ipairs(ss:GetChildren()) do local t = e:FindFirstChild("Toppings") if t then t:Destroy() n = n + 1 end end
task.wait(8)
pcall(collectgarbage, "collect")
local left = 0
for _, e in ipairs(ss:GetChildren()) do if e:FindFirstChild("Toppings") then left = left + 1 end end
print(B.me, "listeners off", off, "| stripped", n, "| toppings back on", left, "| stack parts", #ss:GetDescendants(), "| mem", math.floor(St:GetTotalMemoryUsageMb()))
