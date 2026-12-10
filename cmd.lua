--id:1796946122832
--to:FlamedYou2,Lightning_God121,PINKYSAYSG,trashgame6o9,Trashgame6o9o,GrayHairedFairy
if B.me == "GrayHairedFairy" then
  local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
  local LP = game.Players.LocalPlayer
  SAB.S.running = false
  local t0 = os.clock()
  local got
  repeat task.wait(0.2) got = LP:GetAttribute("SquishyEquipped") until got or os.clock() - t0 > 95
  local m0 = LP.MoneyValue.Value
  if got and not SAB.IX.isLimited(got) then pcall(function() game.ReplicatedStorage.Remotes.SellSquishy:FireServer() end) task.wait(1.5) end
  for i = 1, 60 do T.up.at = 0 local b0 = T.up.bought pcall(T.upgrades) if T.up.bought == b0 then break end task.wait(1.5) end
  SAB.S.running = true
  print(B.me, "got", tostring(got), ("sold +%.3g"):format(LP.MoneyValue.Value - m0), "stations", LP:GetAttribute("WaxStations"), "floors", SAB.S.plot:GetAttribute("FloorsUnlocked"), "packs", LP:GetAttribute("StackPacks"), "|", T.up.msg)
  return
end
task.wait(3)
getgenv().SAB_BOOST_TARGET = { FlamedYou2 = "GrayHairedFairy", Lightning_God121 = "GrayHairedFairy", PINKYSAYSG = "GrayHairedFairy", trashgame6o9 = "GrayHairedFairy", Trashgame6o9o = "GrayHairedFairy" }
-- (Dec 10, temporary - the user's "give butters to alt and sell the butter so they have money to max out
-- the base") On a full account: give the butter in hand - or buy the one on the pad - worth >= 1e20 to the
-- new account named in TARGET[B.me]; that one then runs boost_sell.lua. Never a Limited.
local TARGET = getgenv().SAB_BOOST_TARGET or {}
local to = TARGET[B.me]
if not to then return end
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local SI = require(game.ReplicatedStorage.Modules.SquishyInfo)
local pl = game.Players:FindFirstChild(to)
if not pl then print(B.me, "no", to) return end
local MIN = getgenv().SAB_BOOST_MIN or 2e21 -- (a whole base - 24 stations, 4 floors, 10 stack packs - cost under 1e21)
local ok, err = pcall(function()
  local held = LP:GetAttribute("SquishyEquipped")
  local t00 = os.clock()
  while not held and os.clock() - t00 < 70 do -- (the lever goes on meanwhile: a pricey one lands within a minute or so)
    local p = SAB.S.plot
    local rs = p.RolledSquishy:GetChildren()[1]
    local info = rs and SI[rs.Name]
    if rs and info and (tonumber(info.price) or 0) >= MIN and not SAB.IX.isLimited(rs.Name) and LP.MoneyValue.Value > info.price * 2 then
      SAB.S.running = false
      local ph = p.RolledSquishyPlaceHolder
      local b = ph:FindFirstChild("BuyPrompt", true)
      local at = b and b.Parent
      local pos = at and (at:IsA("Attachment") and at.WorldPosition or (at:IsA("BasePart") and at.Position))
      if pos then LP.Character.HumanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(0, 2, 3)) end
      task.wait(0.5)
      pcall(fireproximityprompt, b)
      local t0 = os.clock() repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
      held = LP:GetAttribute("SquishyEquipped")
      if not held then SAB.S.running = true end
    end
    if not held then task.wait(0.15) end
  end
  SAB.S.running = false
  if not held or SAB.IX.isLimited(held) or (tonumber(SI[held] and SI[held].price) or 0) < MIN then print(B.me, "nothing worth giving (" .. tostring(held) .. ")") return end
  local th = T.streamIn and T.streamIn(pl) or (pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"))
  if not th then print(B.me, "could not reach", to) return end
  for i = 1, 4 do
    LP.Character.HumanoidRootPart.CFrame = th.CFrame * CFrame.new(0, 0, -3)
    task.wait(0.5)
    local gp = th:FindFirstChild("GivePrompt")
    if gp and gp.Enabled then pcall(fireproximityprompt, gp) end
    local t0 = os.clock() repeat task.wait(0.2) until not LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 3
    if not LP:GetAttribute("SquishyEquipped") then print(B.me, "gave", held, "to", to) return end
  end
  print(B.me, "could not give", held, "to", to)
end)
SAB.S.running = true
if not ok then print(B.me, "error", err) end
