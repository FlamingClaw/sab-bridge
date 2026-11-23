--id:1795403249628
local plr = game.Players.LocalPlayer
local c = plr.Character
local seat
for _, s in ipairs(workspace.NightSeats:GetChildren()) do if s:GetAttribute("Occupant") == plr.UserId then seat = s end end
print("seated on", seat and seat.Position, "boost", plr:GetAttribute("CampfireBoost"), "pos", c:GetPivot().Position)
local SAB = getgenv().SAB
print("farm busy", SAB.S.busyText, SAB.S.busy)
c:PivotTo(CFrame.new(c:GetPivot().Position + Vector3.new(0, 3, 40)))
task.wait(1.5)
print("after a 40-stud teleport: occupant", seat and seat:GetAttribute("Occupant"), "seated", plr:GetAttribute("SitServiceSeated"), "boost", plr:GetAttribute("CampfireBoost"), "pos", c:GetPivot().Position)
