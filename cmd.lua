--id:1795367006615
local SAB = getgenv().SAB
local R = game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation
local L = {}
for _, c in ipairs(getconnections(R.OnClientEvent)) do local s = "?" pcall(function() s = debug.info(c.Function, "s") end) L[#L + 1] = s:sub(1, 40) .. (c.Enabled == false and " [off]" or " [on]") end
print("roll listeners:", table.concat(L, " | "))
print("info:", SAB.U.info.Text)
