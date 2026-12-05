--id:1796501870053
--to:all
local LS = game:GetService("LogService")
local n = 0
local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
task.wait(10) c:Disconnect()
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
local LP = game.Players.LocalPlayer
local ver = "?"
pcall(function() for _, d in ipairs(LP.PlayerGui.SABFarmGui:GetDescendants()) do if d:IsA("TextLabel") and tostring(d.Text):find("CHURN v") then ver = d.Text:match("CHURN v%d+") break end end end)
print(B.me, "overflow/10s", n, "| CHURN", ver, "| NC", type(G.SAB_NC), "| team v" .. tostring(T and T.version), "| running", tostring(SAB and SAB.S.running), tostring(SAB and SAB.S.reason):sub(1, 55), "| mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()), "| AA", tostring(game.ReplicatedStorage.AdminAbuseClient:GetAttribute("Phase")), tostring(game.ReplicatedStorage.AdminAbuseClient:GetAttribute("Kind")))
