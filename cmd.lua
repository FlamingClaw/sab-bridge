--id:1796665954856
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage")
local res = {}
for _, n in ipairs({ "ThanksgivingAction", "ClanRequest", "AdventAction" }) do
  local r = RS.Remotes:FindFirstChild(n)
  local done = false
  task.spawn(function() local ok, v = pcall(function() return r:InvokeServer("state") end) done = ok and type(v) or ("err " .. tostring(v)) end)
  local t0 = os.clock() while not done and os.clock() - t0 < 8 do task.wait(0.2) end
  res[#res + 1] = n .. "=" .. tostring(done)
end
print(B.me, "ping", math.floor(game.Players.LocalPlayer:GetNetworkPing() * 1000), "| ", table.concat(res, " "), "| time", os.date("%H:%M:%S"))
