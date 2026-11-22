--id:1795358606796
local RunS = game:GetService("RunService")
local function fps(t) local f, t0 = 0, os.clock() local c = RunS.RenderStepped:Connect(function() f = f + 1 end) task.wait(t or 4) c:Disconnect() return math.floor(f / (os.clock() - t0) * 10) / 10 end
local function hb() local f, sum, mx = 0, 0, 0 local c = RunS.Heartbeat:Connect(function(dt) f = f + 1 sum = sum + dt if dt > mx then mx = dt end end) task.wait(3) c:Disconnect() return ("avg frame %.0f ms, worst %.0f ms"):format(sum / f * 1000, mx * 1000) end
pcall(setfpscap, 60)
task.wait(1)
print("uncapped:", fps(), hb())
local groups = {
  glaze = { "GlazeHandler" }, squishy = { "SquishyHandler" }, conveyor = { "ConveyorHandler" }, deck = { "DeckHandler" },
  pets = { "PetHandler.Walker", "PetHandler.Meadow" }, skins = { "BaseSkinHandler.Cannon", "BaseSkinHandler.TeleportPads" },
  ui = { "StateManager" }, misc = { "StairsGateHandler", "FloorTeleportHandler.SignDodge", "GiftRevealHandler", "TutorialHandler" },
}
local off = {}
local function setGroup(name, on)
  for _, sig in ipairs({ RunS.RenderStepped, RunS.Heartbeat }) do
    for _, c in ipairs(getconnections(sig)) do
      local src = "" pcall(function() local s = getfenv(c.Function).script src = s and s:GetFullName() or "" end)
      for _, pat in ipairs(groups[name]) do if src:find(pat, 1, true) then if on then c:Enable() else c:Disable() end end end
    end
  end
end
for _, g in ipairs({ "glaze", "squishy", "conveyor", "deck", "pets", "skins", "ui", "misc" }) do
  setGroup(g, false) task.wait(0.5)
  print("without " .. g .. ":", fps(3))
  setGroup(g, true) task.wait(0.5)
end
-- animations on everything but player characters
local n = 0
for _, a in ipairs(workspace:GetDescendants()) do
  if a:IsA("Animator") and not game.Players:GetPlayerFromCharacter(a:FindFirstAncestorOfClass("Model")) then
    for _, tr in ipairs(a:GetPlayingAnimationTracks()) do n = n + 1 end
  end
end
print("animation tracks playing (non-player):", n)
pcall(setfpscap, getgenv().SAB.CFG.FpsCap > 0 and getgenv().SAB.CFG.FpsCap or 60)
