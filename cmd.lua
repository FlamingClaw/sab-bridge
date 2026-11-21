--id:1795255065273
local B = ...
local SAB = getgenv().SAB
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
if not SAB.CFG.AutoIndex then tap(SAB.U.ixT) end
if (SAB.CFG.Best or 0) ~= 1 then repeat tap(SAB.U.bestT) until SAB.CFG.Best == 1 end
if not SAB.CFG.BestCrate then tap(SAB.U.bcT) end
if not SAB.CFG.Shower then tap(SAB.U.shT) end
task.wait(8)
print(SAB.U.ixT.Text, "|", SAB.U.bestT.Text, "|", SAB.U.bcT.Text, "|", SAB.U.shT.Text)
print("status:", SAB.IX.msg, "| buying line:", SAB.U.tgt.Text)
print("rules:", game.Players.LocalPlayer:GetAttribute("AutoRollRules"), "| sent", SAB.IX.sentAt > 0)
SAB.U.cfgName.Text = "apple pie" tap(SAB.U.cfgSave)
print("config:", SAB.U.cfgMsg.Text, "| rejoin", SAB.CFG.Rejoin, "autostart", SAB.CFG.AutoStart)
print("reason:", SAB.S.reason)
