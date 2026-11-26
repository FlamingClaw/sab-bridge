--id:1795712638717
--to:all
local SAB = getgenv().SAB
SAB.CFG.HideHud = false
pcall(SAB.PF.applyAll)
pcall(SAB.saveConfig, "acct_" .. B.me)
local T = getgenv().SAB_TEAM
print(B.me, "HideHud", SAB.CFG.HideHud, "| saved acct_" .. B.me, "| upgrades done", T.up.max, T.up.msg, "| free", game:GetService("Players").LocalPlayer:GetAttribute("WaxStations"), "| mode", T.mode)
