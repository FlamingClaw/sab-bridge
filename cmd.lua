--id:1795642819921
--to:PINKYSAYSG
-- rejoin this same server; bridge + CHURN + alt settings come back by themselves
local SAB = getgenv().SAB
if SAB then SAB.CFG.Rejoin = false end
local boot = [==[
repeat task.wait() until game:IsLoaded()
task.wait(3)
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/bridge.lua?t=" .. tick()))() end)
task.wait(2)
local G = getgenv()
if not G.SAB then pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))() end) end
local t0 = os.clock()
while not G.SAB and os.clock() - t0 < 90 do task.wait(1) end
local SAB = G.SAB
if not SAB then return end
local CFG, HX, PF = SAB.CFG, SAB.HX, SAB.PF
CFG.Rejoin = false
CFG.Help = true
CFG.MemLimit = 3000
local LP = game:GetService("Players").LocalPlayer
if LP.Name == "o_oFlame3" then
  CFG.AutoRoll = true; CFG.BestCrate = true; CFG.Targets.sushi = true
  local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
  for n, v in pairs(SI) do if type(v) == "table" and v.rarity == "Divine" then CFG.Targets[n:lower():gsub("butter$", "")] = true end end
else
  local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
  for n, v in pairs(SI) do if type(v) == "table" and v.rarity ~= "Limited" then CFG.Targets[n:lower():gsub("butter$", "")] = true end end
end
if not HX._due0 then HX._due0 = HX.due end
HX.due = function()
  local m = PF.mem
  local cap = (CFG.MemLimit or 0) > 0 and math.floor(CFG.MemLimit * 0.72) or 900
  if m and m <= cap then PF.mem = 0 end
  local ok, r = pcall(HX._due0)
  PF.mem = m
  return ok and r or false
end
G.SAB_ALT_BOOT = os.time()
]==]
local q = queue_on_teleport or queueonteleport
q(boot)
local TS = game:GetService("TeleportService")
print(B.me, "rejoining job", game.JobId:sub(1, 8))
task.delay(2, function()
  local ok, err = pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, game:GetService("Players").LocalPlayer) end)
  if not ok then B.upload("out/rejoin_" .. B.me .. ".txt", "teleport failed: " .. tostring(err)) end
end)
TS.TeleportInitFailed:Connect(function(_, res, msg) B.upload("out/rejoin_" .. B.me .. ".txt", "TeleportInitFailed " .. tostring(res) .. " " .. tostring(msg)) end)
