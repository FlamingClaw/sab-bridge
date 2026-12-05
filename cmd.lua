--id:1796490985808
--to:all
local LP = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local mv = LP:FindFirstChild("MoneyValue")
local t0 = os.clock()
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local dt = os.clock() - t0
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
print(B.me, "Loaded", tostring(LP:GetAttribute("Loaded")), "| money", mv and tostring(mv.Value) or "no MoneyValue", "| inc", tostring(LP:GetAttribute("IncomePerSecond")), "| stack call", tostring(ok), ok and type(v) == "table" and v.state and #(v.state.entries or {}) or tostring(v), ("%.1fs"):format(dt),
  "| SAB", type(SAB), SAB and tostring(SAB.S.running) or "", SAB and tostring(SAB.S.reason):sub(1, 60) or "", "| team", T and tostring(T.version) or "none", "| ping", math.floor(LP:GetNetworkPing() * 1000), "ms | in game", math.floor(workspace.DistributedGameTime), "s")
