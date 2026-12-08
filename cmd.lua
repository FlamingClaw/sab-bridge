--id:1796708528578
--to:FlamedYou2
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine, os.clock() end
local out = {}
local function add(s) out[#out + 1] = s end
SAB.S.running = false
task.wait(1)
local plot = T.myPlot and T.myPlot()
local pad = SAB.padInfo and SAB.padInfo()
local held = LP:GetAttribute("SquishyEquipped")
add("held0=" .. tostring(held))
if not held then
  local h = workspace.Plots:FindFirstChild(tostring(LP:GetAttribute("Plot") or "")) 
  -- find my plot via team helper path
  local b
  for _, p in ipairs(workspace.Plots:GetChildren()) do
    if p:GetAttribute("Owner") == LP.UserId or p:GetAttribute("OwnerId") == LP.UserId or (p:FindFirstChild("Owner") and p.Owner.Value == LP) then
      local ph = p:FindFirstChild("RolledSquishyPlaceHolder")
      b = ph and ph:FindFirstChild("BuyPrompt", true)
      local rs = p:FindFirstChild("RolledSquishy")
      add("pad=" .. tostring(rs and rs:GetChildren()[1] and rs:GetChildren()[1].Name))
      if b then LP.Character.HumanoidRootPart.CFrame = ph.CFrame * CFrame.new(0, 3, 0) task.wait(0.4) pcall(fireproximityprompt, b) end
    end
  end
  local t0 = os.clock() repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
  held = LP:GetAttribute("SquishyEquipped")
  add("bought=" .. tostring(held) .. " prompt=" .. tostring(b ~= nil))
end
local lim = SAB.IX and SAB.IX.isLimited and SAB.IX.isLimited(held)
if held and not lim and not tostring(held):find("FunnelCake") then
  local to = game.Players:FindFirstChild("PINKYSAYSG")
  local m0 = mine() add("mine0=" .. tostring(m0))
  local th = to.Character.HumanoidRootPart
  LP.Character.HumanoidRootPart.CFrame = th.CFrame * CFrame.new(0, 0, -3)
  task.wait(0.8)
  local gp = th:FindFirstChild("GivePrompt")
  if gp and gp.Enabled then pcall(fireproximityprompt, gp) add("via prompt") else pcall(function() RS.Remotes.GiveSquishy:FireServer(to) end) add("via remote") end
  local t0 = os.clock() repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") == nil or os.clock() - t0 > 4
  add("given=" .. tostring(LP:GetAttribute("SquishyEquipped") == nil))
  task.wait(1) add("mine1=" .. tostring(mine()))
  task.wait(5) add("mine2=" .. tostring(mine()))
else add("skip held=" .. tostring(held) .. " lim=" .. tostring(lim)) end
SAB.S.running = true
print(B.me, table.concat(out, " | "))
