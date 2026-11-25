--id:1795640430201
local B = ...
local r = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction
local ok, v = pcall(function() return r:InvokeServer("state") end)
B.post("tgstate", B.ser(ok and v or ("ERR " .. tostring(v)), 6, 200))
print("ok", ok, type(v))
