--id:1794963950008
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes.PetRequest
local function eq(i) for _ = 1, 8 do local ok, r = pcall(R.InvokeServer, R, "teamEquip", i) if ok and type(r) == "table" and r.ok then return true end task.wait(0.6) end end
for trial = 1, 3 do
  eq(1) task.wait(12)
  local s0 = LP:GetAttribute("PetSocialWax")
  local t0 = os.clock()
  eq(2)
  local tw = os.clock()
  local changedAt
  while os.clock() - tw < 15 do
    if LP:GetAttribute("PetSocialWax") == 0.2 then changedAt = os.clock() - tw break end
    task.wait(0.1)
  end
  print(("trial %d: social wax %s -> 0.2 after %s s (server time %.2f)"):format(trial, tostring(s0), changedAt and string.format("%.1f", changedAt) or "never", workspace:GetServerTimeNow() % 60))
end
eq(1)
