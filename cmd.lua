--id:1795962310621
--to:FlamedYou2
local SAB = getgenv().SAB
local PF = SAB.PF
local St = game:GetService("Stats")
local polls, re = {}, nil
for _, f in ipairs(getgc(false)) do
  if type(f) == "function" and (type(islclosure) ~= "function" or islclosure(f)) then
    local ok, src, nm = pcall(debug.info, f, "sn")
    if ok and type(src) == "string" and src:find("ToppingCullHandler", 1, true) then
      if nm == "poll" then polls[#polls + 1] = f elseif nm == "retarget" then re = f end
    end
  end
end
PF.tcExtra = PF.tcExtra or {}
local hooked = 0
for _, f in ipairs(polls) do
  if f ~= (PF.tc and PF.tc.poll) and not PF.tcExtra[f] then
    local ok, old = pcall(hookfunction, f, function() end)
    if ok then PF.tcExtra[f] = old hooked = hooked + 1 end
  end
end
if re then pcall(debug.setupvalue, re, 1, -1000) pcall(re) end
task.wait(3)
local n = 0
for _, d in ipairs(workspace.Plots:GetDescendants()) do
  if d.Name == "Toppings" and d:IsA("Model") and d.Parent and d.Parent.Name ~= "Proxy" and #d:GetDescendants() > 60 then pcall(function() d:Destroy() end) n = n + 1 end
end
task.wait(12)
pcall(collectgarbage, "collect")
local back = 0
for _, d in ipairs(workspace.Plots:GetDescendants()) do if d.Name == "Toppings" and d:IsA("Model") and d.Parent and d.Parent.Name ~= "Proxy" and #d:GetDescendants() > 60 then back = back + 1 end end
print(B.me, "polls", #polls, "newly hooked", hooked, "| removed", n, "| back after 12 s", back, "| plot parts", #workspace.Plots:GetDescendants(), "| mem", math.floor(St:GetTotalMemoryUsageMb()))
