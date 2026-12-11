--id:1796953062841
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local r = RS:FindFirstChild("TradeRequest", true)
local pl = game.Players:FindFirstChild("Trashgame6o9o")
local T = getgenv().SAB_TEAM
-- wait until the main's own attempt is idle
local t0 = os.clock()
while T.tr.active and os.clock() - t0 < 30 do task.wait(0.2) end
local ok, v = pcall(r.InvokeServer, r, "invite", pl)
local s = type(v) == "table" and game:GetService("HttpService"):JSONEncode(v) or tostring(v)
task.wait(2)
local st = T.tr.state
pcall(r.InvokeServer, r, "cancel")
local ok2, v2 = pcall(r.InvokeServer, r, "invite", pl.UserId)
local s2 = type(v2) == "table" and game:GetService("HttpService"):JSONEncode(v2) or tostring(v2)
task.wait(1)
pcall(r.InvokeServer, r, "cancel")
local dist = (pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") and game.Players.LocalPlayer.Character and (pl.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
print(B.me, "invite(player):", ok, s:sub(1, 300), "| invite(userId):", ok2, s2:sub(1, 300), "| dist", tostring(dist), "char", tostring(pl.Character))
