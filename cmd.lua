--id:1795366102415
local st = game:GetService("Stats")
local SAB = getgenv().SAB
print("mem", st:GetTotalMemoryUsageMb(), "instances", st.InstanceCount, "moving", st.MovingPrimitivesCount, "prims", st.PrimitivesCount)
print("farm", SAB.S.running, SAB.S.reason, "busy", SAB.S.busyText, "fps", SAB.PF.fps)
for i = math.max(1, #SAB.logAll - 8), #SAB.logAll do print(SAB.logAll[i]) end
local c = game.Players.LocalPlayer.Character
print("pos", c and c:GetPivot().Position)
local n = 0 for _ in ipairs(workspace:GetDescendants()) do n = n + 1 end
print("workspace descendants", n)
