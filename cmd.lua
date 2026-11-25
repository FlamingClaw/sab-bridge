--id:1795644946577
--to:o_oFlame3
local LP = game:GetService("Players").LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("EditStackHandler", true)
local ok, c = pcall(decompile, s)
B.post("esh", ok and tostring(c) or "fail")
local R = game:GetService("ReplicatedStorage").Remotes.EditStack
local r = table.pack(pcall(R.InvokeServer, R, "State", nil))
B.post("esstate", B.ser(r, 6, 400))
print(B.me, "posted")
