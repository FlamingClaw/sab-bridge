--id:1795403226064
local SAB = getgenv().SAB
local plr = game.Players.LocalPlayer
local c = plr.Character
local free
for _, s in ipairs(workspace.NightSeats:GetChildren()) do
    if s.Name == "LogSeat" and not s:GetAttribute("Occupant") and s:FindFirstChildOfClass("ProximityPrompt") then free = s break end
end
print("free", free and free.Position)
if not free then return end
SAB.S.running = false
local p = free:FindFirstChildOfClass("ProximityPrompt")
c:PivotTo(CFrame.new(free.Position + free.CFrame.LookVector * 2 + Vector3.new(0, 3, 0)))
task.wait(0.3)
fireproximityprompt(p)
task.wait(1)
print("Occupant", free:GetAttribute("Occupant"), "me", plr.UserId, "boost", plr:GetAttribute("CampfireBoost"))
local h = c:FindFirstChildOfClass("Humanoid")
print("sit", h.Sit, h.SeatPart, "anchored", c.HumanoidRootPart.Anchored)
local a = {} for k, v in pairs(plr:GetAttributes()) do local n = tostring(k):lower() if n:find("camp") or n:find("seat") or n:find("sit") or n:find("fire") then a[#a + 1] = k .. "=" .. tostring(v) end end
print("attrs", table.concat(a, " "))
local ca = {} for k, v in pairs(c:GetAttributes()) do ca[#ca + 1] = k .. "=" .. tostring(v) end
print("char attrs", table.concat(ca, " "))
SAB.S.running = true
task.wait(4)
print("after 4s (farm running): Occupant", free:GetAttribute("Occupant"), "boost", plr:GetAttribute("CampfireBoost"), "pos", c:GetPivot().Position)
