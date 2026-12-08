--id:1796708999989
--to:FlamedYou2,PINKYSAYSG,Lightning_God121,Trashgame6o9o,trashgame6o9
local me = B.me
local HUB = "FlamedYou2"
local OTH = { "PINKYSAYSG", "Lightning_God121", "Trashgame6o9o", "trashgame6o9" }
local isIn = me == HUB for _, n in ipairs(OTH) do if n == me then isIn = true end end
if not isIn then return end
local SAB = getgenv().SAB
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine end
local out, t00 = {}, os.clock()
local function add(s) out[#out + 1] = ("%.1f %s"):format(os.clock() - t00, s) end
local function giveTo(n)
  local to = game.Players:FindFirstChild(n)
  local th = to and to.Character and to.Character:FindFirstChild("HumanoidRootPart")
  if not th or to:GetAttribute("SquishyEquipped") then return false end
  LP.Character.HumanoidRootPart.CFrame = th.CFrame * CFrame.new(0, 0, -3)
  task.wait(0.35)
  local gp = th:FindFirstChild("GivePrompt")
  if gp and gp.Enabled then pcall(fireproximityprompt, gp) end
  local t0 = os.clock() repeat task.wait(0.1) until LP:GetAttribute("SquishyEquipped") == nil or os.clock() - t0 > 1.5
  return LP:GetAttribute("SquishyEquipped") == nil
end
SAB.S.running = false
local ok, e = pcall(function()
  task.wait(1)
  if me == HUB then
    local ar0 = LP:GetAttribute("AutoRollOn")
    if not LP:GetAttribute("SquishyEquipped") then
      local p = SAB.S.plot
      local ph = p and p:FindFirstChild("RolledSquishyPlaceHolder")
      local a = ph and ph:FindFirstChild("BuyPromptAttachment")
      local b = (a and a:FindFirstChild("BuyPrompt")) or (ph and ph:FindFirstChild("BuyPrompt", true))
      if b then LP.Character.HumanoidRootPart.CFrame = ph.CFrame * CFrame.new(0, 3, 0) task.wait(0.5) pcall(fireproximityprompt, b) end
      local t0 = os.clock() repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
    end
    add("hold " .. tostring(LP:GetAttribute("SquishyEquipped")) .. " mine " .. tostring(mine()))
    local i = 1
    while os.clock() - t00 < 60 and i <= #OTH do
      local held = LP:GetAttribute("SquishyEquipped")
      if held and not SAB.IX.isLimited(held) and not tostring(held):find("FunnelCake") then
        if giveTo(OTH[i]) then add("gave->" .. OTH[i] .. " mine " .. tostring(mine())) i = i + 1 else add("no->" .. OTH[i]) task.wait(1) end
      else task.wait(0.2) end
    end
    for k = 1, 4 do task.wait(3) add("mine " .. tostring(mine())) end
  else
    while os.clock() - t00 < 70 do
      local held = LP:GetAttribute("SquishyEquipped")
      if held and not SAB.IX.isLimited(held) and not tostring(held):find("FunnelCake") then
        local m0 = mine()
        if giveTo(HUB) then add("gave->hub mine " .. tostring(m0) .. "->" .. tostring(mine())) break else task.wait(1) end
      else task.wait(0.2) end
    end
  end
end)
SAB.S.running = true
add("end " .. tostring(ok) .. " " .. tostring(e))
print(me, table.concat(out, " | "))
