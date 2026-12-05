--id:1796488970620
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local n = 0
for _, e in ipairs(ok and v.state and v.state.entries or {}) do if tostring(e.name):find("Pecan") then n = n + 1 end end
print(B.me, "pecan in stack", n, "held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")))
