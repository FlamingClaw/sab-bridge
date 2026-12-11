--id:1796954136981
--to:Trashgame6o9o
local RS = game:GetService("ReplicatedStorage")
local r = {}
local done = false
task.spawn(function() local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) r.clan = ok and type(v) or ("err " .. tostring(v)) done = true end)
local d2 = false
task.spawn(function() local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end) r.stack = ok and type(v) or "err" d2 = true end)
local t0 = os.clock() while (not done or not d2) and os.clock() - t0 < 15 do task.wait(0.2) end
print(B.me, "clan", tostring(r.clan), "stack", tostring(r.stack), "in", math.floor(os.clock() - t0), "s")
