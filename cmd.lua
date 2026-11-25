--id:1795648782422
--to:FlamedYou2,Lightning_God121,PINKYSAYSG
local LP = game:GetService("Players").LocalPlayer
local r = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction
local b = LP:GetAttribute("ThanksgivingReady")
local res = table.pack(pcall(r.InvokeServer, r, "claimAll"))
task.wait(2)
local st = r:InvokeServer("state")
local n = 0 for _ in pairs(st.claimed.free) do n = n + 1 end
print(B.me, "claimAll ->", B.ser(res, 3):gsub("\n%s*", " "), "| ready", b, "->", LP:GetAttribute("ThanksgivingReady"), "| free claimed", n, "| holding", LP:GetAttribute("SquishyEquipped"), "| goldenpulls", LP:GetAttribute("GoldenPulls"))
