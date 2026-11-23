--id:1795403188133
local SAB = getgenv().SAB
local plr = game.Players.LocalPlayer
local pos = workspace.NightCampfire:GetPivot().Position
local c = plr.Character
local ns = workspace.NightSeats
local function seats() local t = {} for _, s in ipairs(ns:GetDescendants()) do if s:IsA("Seat") then t[#t + 1] = s end end return t end
local was = SAB.S.running
SAB.S.running = false
task.wait(0.3)
pcall(SAB.PF.unpin, true)
c:PivotTo(CFrame.new(pos + Vector3.new(0, 4, 10)))
local t0 = os.clock()
while #seats() == 0 and os.clock() - t0 < 8 do task.wait(0.2) end
print(("seats %d after %.1f s near the fire"):format(#seats(), os.clock() - t0))
for _, s in ipairs(seats()) do print("  ", s:GetFullName(), s.Occupant and s.Occupant.Parent.Name or "free") end
SAB.S.running = was
if #seats() > 0 then
    SAB.CF.nextAt = 0
    local ok2, e2 = pcall(SAB.CF.sit)
    print("sit", ok2, e2, "seated", SAB.CF.seat() ~= nil, "boost", plr:GetAttribute("CampfireBoost"))
end
print("ns children", #ns:GetChildren(), "endsAt", game:GetService("ReplicatedStorage"):GetAttribute("WeatherCycle"), "now", workspace:GetServerTimeNow())
