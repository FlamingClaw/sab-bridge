--id:1795648756696
--to:all
local SAB = getgenv().SAB
SAB.CFG.Targets.pecanpie = true
SAB.CFG.Targets.turkey = true
local LP = game:GetService("Players").LocalPlayer
local st = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state")
local n = 0 for _ in pairs(st.claimed and st.claimed.free or {}) do n = n + 1 end
print(B.me, "keeps Pecan Pie + Turkey | ThanksgivingReady", LP:GetAttribute("ThanksgivingReady"), "| rank", st.rank, "free claimed", n)
