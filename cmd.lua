--id:1796708624940
--to:all
local me = B.me
local PART = { FlamedYou2 = "PINKYSAYSG", PINKYSAYSG = "FlamedYou2" }
if not PART[me] then return end
local SAB = getgenv().SAB
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine end
local out, t00 = {}, os.clock()
local function add(s) out[#out + 1] = ("%.1f %s"):format(os.clock() - t00, s) end
SAB.S.running = false
task.wait(1)
local m0 = mine()
if me == "FlamedYou2" and not LP:GetAttribute("SquishyEquipped") then
  local p = SAB.S.plot
  local ph = p and p:FindFirstChild("RolledSquishyPlaceHolder")
  local a = ph and ph:FindFirstChild("BuyPromptAttachment")
  local b = (a and a:FindFirstChild("BuyPrompt")) or (ph and ph:FindFirstChild("BuyPrompt", true))
  if b then LP.Character.HumanoidRootPart.CFrame = ph.CFrame * CFrame.new(0, 3, 0) task.wait(0.5) pcall(fireproximityprompt, b) end
  local t0 = os.clock() repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
  add("bought " .. tostring(LP:GetAttribute("SquishyEquipped")))
end
local gave, fails = 0, 0
while os.clock() - t00 < 75 do
  local held = LP:GetAttribute("SquishyEquipped")
  if held and not SAB.IX.isLimited(held) and not tostring(held):find("FunnelCake") then
    local to = game.Players:FindFirstChild(PART[me])
    local th = to and to.Character and to.Character:FindFirstChild("HumanoidRootPart")
    if th then
      LP.Character.HumanoidRootPart.CFrame = th.CFrame * CFrame.new(0, 0, -3)
      task.wait(0.4)
      local gp = th:FindFirstChild("GivePrompt")
      if gp and gp.Enabled then pcall(fireproximityprompt, gp) end
      local t0 = os.clock() repeat task.wait(0.1) until LP:GetAttribute("SquishyEquipped") == nil or os.clock() - t0 > 3
      if LP:GetAttribute("SquishyEquipped") == nil then gave = gave + 1 add("gave " .. held) else fails = fails + 1 add("refused en=" .. tostring(gp and gp.Enabled)) task.wait(1) end
    end
  else task.wait(0.2) end
end
task.wait(1)
add(("mine %s -> %s gave %d fails %d held %s"):format(tostring(m0), tostring(mine()), gave, fails, tostring(LP:GetAttribute("SquishyEquipped"))))
SAB.S.running = true
print(me, table.concat(out, " | "))
