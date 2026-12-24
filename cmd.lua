--id:1798156051378
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local G = getgenv()
local d = ({ o_oFlame3 = 0, FlamedYou2 = 6, Lightning_God121 = 12, trashgame6o9 = 18, PINKYSAYSG = 24 })[B.me] or 0
task.spawn(function()
  task.wait(d)
  local base = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/479b8f9d5afea13fcdeb6eef7e49fbbb0526c5ea/"
  G.SAB_ALT_BOOT, G.SAB_BOOTING = nil, nil
  G.R96 = "start"
  local ok, e = pcall(function() loadstring(game:HttpGet(base .. "SAB_Farm.lua"))() end)
  G.R96 = "churn " .. tostring(ok) .. " " .. tostring(e)
  local ok2, e2 = pcall(function() loadstring(game:HttpGet(base .. "altboot.lua"))() end)
  G.R96 = G.R96 .. " | boot " .. tostring(ok2) .. " " .. tostring(e2)
end)
print(B.me, "reload queued in", d)
