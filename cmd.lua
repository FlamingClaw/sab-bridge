--id:1797102774966
--to:all
-- Admin abuse server goal (Dec 12, the user OK'd at 13:11): while a server goal is open
-- ("buy, grab or wax butters"), buy whatever lands on the pad and sell it at once - never a Limited,
-- the best butter, a Carnival / Cat Cafe one, or one still missing from the index.
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local AS = RS:FindFirstChild("AdminShow")
local A = RS:FindFirstChild("AdminAbuseClient")
local SIm = require(RS.Modules:FindFirstChild("SquishyInfo", true) or RS:FindFirstChild("SquishyInfo", true))
local SI = SIm.Squishies or SIm.squishies or SIm
getgenv().SAB_GOAL_ID = (getgenv().SAB_GOAL_ID or 0) + 1
local my = getgenv().SAB_GOAL_ID
local ends = (A and A:GetAttribute("EndsAt") or 0) + 60
getgenv().SAB_GOAL_N = getgenv().SAB_GOAL_N or 0
local function held() local h = LP:GetAttribute("SquishyEquipped") return h ~= nil and h ~= "" and h or nil end
local function keep(n)
  if not n then return true end
  if SAB.IX.isLimited and SAB.IX.isLimited(n) then return true end
  local k = n:gsub("Butter$", ""):lower()
  if k == T.BEST then return true end
  if SAB.IX.want and SAB.IX.want(n) then return true end
  local e = SI[n]
  local r = type(e) == "table" and tostring(e.Rarity or e.rarity) or "?"
  if r == "Cat Cafe" or r == "Carnival" or r == "Limited" or r == "?" then return true end
  return false
end
task.spawn(function()
  while getgenv().SAB_GOAL_ID == my and workspace:GetServerTimeNow() < ends do
    if AS:GetAttribute("GoalOpen") == true and (AS:GetAttribute("GoalUntil") or 0) > workspace:GetServerTimeNow() and not T.tr.active then
      local h = held()
      if h and not keep(h) then
        pcall(function() RS.Remotes.SellSquishy:FireServer() end)
        task.wait(0.3)
      elseif not h then
        local P = SAB.S.plot
        local ph = P and P:FindFirstChild("RolledSquishyPlaceHolder")
        local a = ph and ph:FindFirstChild("BuyPromptAttachment")
        local bp = (a and a:FindFirstChild("BuyPrompt")) or (ph and ph:FindFirstChild("BuyPrompt", true))
        local pn = T.padName and T.padName()
        if bp and bp.Enabled and pn and not (SAB.IX.isLimited and SAB.IX.isLimited(pn)) and not tostring(pn):find("Crate") then
          local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
          local wp = a and a.WorldPosition
          if hrp and wp and (hrp.Position - wp).Magnitude > 8 then hrp.CFrame = CFrame.new(wp + Vector3.new(0, 3, 3)) task.wait(0.15) end
          pcall(fireproximityprompt, bp)
          local t0 = os.clock()
          repeat task.wait(0.1) until held() or os.clock() - t0 > 1.5
          if held() then getgenv().SAB_GOAL_N = getgenv().SAB_GOAL_N + 1 end
        end
      end
    end
    task.wait(0.25)
  end
end)
print(B.me, "goal thread on until", ends)
