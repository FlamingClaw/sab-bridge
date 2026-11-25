--id:1795644161047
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
    local need = false
    if ok and type(st) == "table" and st.live then
      for _, q in ipairs(st.quests or {}) do
        if not q.done and (q.kind == "stack" or q.kind == "rare" or q.kind == "buy") then need = true end
      end
    end
    local T = G.SAB.CFG.Targets
    if need then for k in pairs(ALL) do T[k] = true end else for k in pairs(T) do T[k] = nil end end
    G.SAB_ALT_MODE = need and "keep+wax (quest)" or "sell (pulls go on)"
    task.wait(20)
  end
end)
task.wait(3)
print(B.me, "alt rule on:", G.SAB_ALT_MODE)
