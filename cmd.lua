--id:1795962346079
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
    if fn and type(src) == "string" and src:find("Topping", 1, true) and not PF.quiet[fn] then
      if pcall(function() c:Disable() end) then PF.quiet[fn] = c off = off + 1 end
    end
  end
end
local list = {}
for _, d in ipairs(workspace.Plots:GetDescendants()) do
  if d.Name == "Toppings" and d:IsA("Model") and d.Parent and d.Parent.Name ~= "Proxy" and #d:GetDescendants() > 60 then list[#list + 1] = d end
end
local srcs = {}
for _, d in ipairs(list) do
  local b = d.Parent
  for _, sig in ipairs({ b.ChildRemoved, b.ChildAdded, b.DescendantRemoving, b.AncestryChanged, d.AncestryChanged, b.Parent and b.Parent.ChildAdded, b.Parent and b.Parent.ChildRemoved }) do
    if sig then
      local ok, cs = pcall(getconnections, sig)
      for _, c in ipairs(ok and cs or {}) do local s = "" pcall(function() s = debug.info(c.Function, "s") end) if type(s) == "string" and s:find("Topping", 1, true) then srcs[s:match("[%w_]+$") or s] = true end end
      quiet(sig)
    end
  end
end
local n = 0
for _, d in ipairs(list) do pcall(function() d:Destroy() end) n = n + 1 end
task.wait(12)
pcall(collectgarbage, "collect")
local back = 0
for _, d in ipairs(workspace.Plots:GetDescendants()) do if d.Name == "Toppings" and d:IsA("Model") and d.Parent and d.Parent.Name ~= "Proxy" and #d:GetDescendants() > 60 then back = back + 1 end end
local sl = {} for k in pairs(srcs) do sl[#sl + 1] = k end
print(B.me, "listeners off", off, "(" .. table.concat(sl, ",") .. ")", "| removed", n, "| back after 12 s", back, "| plot parts", #workspace.Plots:GetDescendants(), "| mem", math.floor(St:GetTotalMemoryUsageMb()))
