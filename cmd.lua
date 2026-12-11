--id:1796954120410
--to:Trashgame6o9o
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local P = SAB.S.plot
print(B.me, "alive", tostring(T.alive), "role", tostring(T.role), "mode", tostring(T.mode), "clan.at", math.floor((T.clan.at or 0) - os.clock()), "home", T.home.n, "dist", (hrp and P) and math.floor((hrp.Position - P:GetPivot().Position).Magnitude) or "-", "camp", tostring(T.campFirst), "tr", tostring(T.tr.active), "pet.msg", tostring(T.pet.msg), "lognum", #T.log, "running", tostring(SAB.S.running), "reason", tostring(SAB.S.reason):sub(1, 60), "derbyMine", tostring(T.clan.derbyMine))
