--id:1796630629295
--to:all
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
SAB.CFG.GuildXpBuy = false
pcall(SAB.saveConfig, "acct_" .. LP.Name)
local txt = readfile("SAB/configs/acct_" .. LP.Name .. ".txt")
local auto = readfile("SAB/autoload_" .. LP.Name .. ".txt")
local LS = game:GetService("LogService")
local n = 0 local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end) task.wait(4) c:Disconnect()
print(B.me, "CHURN", tostring(SAB.CFG.FarmSpeed ~= nil and SAB.CFG.GuildXpBuy ~= nil and "v37" or "?"), "| switch", tostring(SAB.U and SAB.U.gxpT and SAB.U.gxpT.Text), "| saved", txt:match("B|GuildXpBuy|%d") or "missing", txt:match("N|MemLimit|%d+"), "| autoload ->", auto, "| overflow", n)
