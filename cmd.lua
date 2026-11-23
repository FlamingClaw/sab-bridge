--id:1795403168387
local SAB = getgenv().SAB
local plr = game.Players.LocalPlayer
local pos = workspace.NightCampfire:GetPivot().Position
local ok, e = pcall(function() plr:RequestStreamAroundAsync(pos, 5) end)
print("stream", ok, e)
task.wait(0.5)
local ns = workspace.NightSeats
local seats = {}
for _, s in ipairs(ns:GetDescendants()) do if s:IsA("Seat") then seats[#seats + 1] = s end end
print("seats after stream", #seats)
for _, s in ipairs(seats) do print("  ", s.Name, s.Occupant and s.Occupant.Parent.Name or "free", s:FindFirstChildOfClass("ProximityPrompt") ~= nil) end
if #seats > 0 then
    SAB.CF.nextAt = 0
    local ok2, e2 = pcall(SAB.CF.sit)
    print("sit", ok2, e2, "seated", SAB.CF.seat() ~= nil, "boost", plr:GetAttribute("CampfireBoost"))
    local a = {} for k, v in pairs(plr:GetAttributes()) do if tostring(k):lower():find("camp") or tostring(k):lower():find("fire") or tostring(k):lower():find("seat") then a[#a + 1] = k .. "=" .. tostring(v) end end
    print("attrs", table.concat(a, " "))
end
