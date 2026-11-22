--id:1795365725919
local SAB = getgenv().SAB
print("running", SAB.S.running, "reason", SAB.S.reason, "fps", SAB.PF.fps, "mem", SAB.PF.mem)
for i = math.max(1, #SAB.logAll - 25), #SAB.logAll do print(SAB.logAll[i]) end
local c = game.Players.LocalPlayer.Character
print("pos", c and c:GetPivot().Position, "hold", SAB.PF.hold)
