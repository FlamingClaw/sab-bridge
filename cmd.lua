--id:1795644256235
--to:FlamedYou2,PINKYSAYSG,Lightning_God121
-- alts: keep/wax butters only while a quest needs it (wax / rare / buy); otherwise sell so pulls keep going
local G = getgenv()
G.SAB_ALT_LOOP = (G.SAB_ALT_LOOP or 0) + 1
local me = G.SAB_ALT_LOOP
local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
local ALL = {}
for n, v in pairs(SI) do if type(v) == "table" and v.rarity ~= "Limited" then ALL[(n:lower():gsub("butter$", ""))] = true end end
local r = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction
G.SAB_ALT_MODE = "?"
task.spawn(function()
  while G.SAB_ALT_LOOP == me and G.SAB and G.SAB.S.alive do
    local ok, st = pcall(function() return r:InvokeServer("state") end)
    local need, open = false, false
    if ok and type(st) == "table" and st.live then
      for _, q in ipairs(st.quests or {}) do
        if not q.done then open = true end
        if not q.done and (q.kind == "stack" or q.kind == "rare" or q.kind == "buy") then need = true end
      end
    end
    -- the campfire seat holds every walking job, so it waits until the day's quests are done
    local C = G.SAB.CFG
    if open and C.Campfire then
      C.Campfire = false
      local hum = game:GetService("Players").LocalPlayer.Character and game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
      pcall(function() game:GetService("ReplicatedStorage").Remotes.LeaveSeat:FireServer() end)
      if hum and hum.Sit then hum.Sit = false; hum.Jump = true end
    elseif not open and ok and not C.Campfire then
      C.Campfire = true; G.SAB.CF.nextAt = 0
    end
    local T = G.SAB.CFG.Targets
    if need then for k in pairs(ALL) do T[k] = true end else for k in pairs(T) do T[k] = nil end end
    G.SAB_ALT_MODE = (need and "keep+wax (quest)" or "sell (pulls go on)") .. (open and ", campfire waits" or ", campfire on")
    task.wait(20)
  end
end)
task.wait(3)
print(B.me, "alt rule on:", G.SAB_ALT_MODE)
