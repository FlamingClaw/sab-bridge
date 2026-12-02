--id:1796239291685
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
print(B.me, "CHURN", tostring(SAB and (SAB.VERSION or (SAB.CFG and SAB.CFG.VERSION))), "| in game", math.floor(workspace.DistributedGameTime / 60), "min | team log1", tostring(T.log[1]):sub(1, 60), "| HugeFirst", tostring(SAB.CFG.HugeFirst), "RenderBlack", tostring(SAB.CFG.RenderBlack), "| cash", tostring(game.Players.LocalPlayer.leaderstats and game.Players.LocalPlayer.leaderstats:FindFirstChildWhichIsA("ValueBase") and game.Players.LocalPlayer.leaderstats:FindFirstChildWhichIsA("ValueBase").Value))
