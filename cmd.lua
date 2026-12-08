--id:1796708863649
--to:FlamedYou2,PINKYSAYSG,Lightning_God121
local me = B.me
local RING = { "FlamedYou2", "PINKYSAYSG", "Lightning_God121" }
local isIn = false for _, n in ipairs(RING) do if n == me then isIn = true end end
if not isIn then return end
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local out, t00 = {}, os.clock()
local function add(s) out[#out + 1] = ("%.1f %s"):format(os.clock() - t00, s) end
SAB.S.running = false
local ok, e = pcall(function()
  task.wait(1)
  local held0 = LP:GetAttribute("SquishyEquipped")
  if me == "FlamedYou2" and not held0 then
    local p = SAB.S.plot
    local ph = p and p:FindFirstChild("RolledSquishyPlaceHolder")
    local a = ph and ph:FindFirstChild("BuyPromptAttachment")
    local b = (a and a:FindFirstChild("BuyPrompt")) or (ph and ph:FindFirstChild("BuyPrompt", true))
    local mv = LP.MoneyValue.Value
    if b then LP.Character.HumanoidRootPart.CFrame = ph.CFrame * CFrame.new(0, 3, 0) task.wait(0.5) pcall(fireproximityprompt, b) end
    local t0 = os.clock() repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
    add(("bought %s for %.3g"):format(tostring(LP:GetAttribute("SquishyEquipped")), mv - LP.MoneyValue.Value))
  end
  local last = {}
  while os.clock() - t00 < 70 do
    local held = LP:GetAttribute("SquishyEquipped")
    if held and not SAB.IX.isLimited(held) and not tostring(held):find("FunnelCake") then
      local done = false
      for _, n in ipairs(RING) do
        if n ~= me and not done then
          local to = game.Players:FindFirstChild(n)
          local th = to and to.Character and to.Character:FindFirstChild("HumanoidRootPart")
          if th and not to:GetAttribute("SquishyEquipped") then
            LP.Character.HumanoidRootPart.CFrame = th.CFrame * CFrame.new(0, 0, -3)
            task.wait(0.35)
            local gp = th:FindFirstChild("GivePrompt")
            if gp and gp.Enabled then pcall(fireproximityprompt, gp) end
            local t0 = os.clock() repeat task.wait(0.1) until LP:GetAttribute("SquishyEquipped") == nil or os.clock() - t0 > 1.5
            if LP:GetAttribute("SquishyEquipped") == nil then done = true add("gave->" .. n) else add("no->" .. n) end
          end
        end
      end
      if not done then task.wait(1.5) end
    else task.wait(0.2) end
  end
end)
SAB.S.running = true
add("end ok=" .. tostring(ok) .. " " .. tostring(e) .. " held " .. tostring(LP:GetAttribute("SquishyEquipped")))
print(me, table.concat(out, " | "))
