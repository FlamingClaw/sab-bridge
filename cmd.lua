--id:1795644788870
--to:all
local LP = game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes.RedeemCode
local before = { LP:GetAttribute("FinishCredits"), LP:GetAttribute("FinishAllCredits") }
local ok, res = pcall(R.InvokeServer, R, "WAX")
task.wait(2)
print(B.me, "redeem WAX:", ok, B.ser(res, 3))
print("FinishCredits", before[1], "->", LP:GetAttribute("FinishCredits"), "| FinishAllCredits", before[2], "->", LP:GetAttribute("FinishAllCredits"))
