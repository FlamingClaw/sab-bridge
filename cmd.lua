--id:1795403118543
local ns = workspace:FindFirstChild("NightSeats")
local plr = game.Players.LocalPlayer
print("NightSeats", ns, ns and #ns:GetChildren())
for _, s in ipairs(ns and ns:GetDescendants() or {}) do
    local a = {} for k, v in pairs(s:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end
    local extra = ""
    if s:IsA("Seat") then extra = " occ=" .. tostring(s.Occupant and s.Occupant.Parent.Name) .. " disabled=" .. tostring(s.Disabled) end
    if s:IsA("ProximityPrompt") then extra = " prompt '" .. s.ActionText .. "' enabled=" .. tostring(s.Enabled) .. " dist=" .. s.MaxActivationDistance end
    print("  " .. s:GetFullName() .. " [" .. s.ClassName .. "]" .. extra .. " " .. table.concat(a, " "))
end
local nc = workspace.NightCampfire
local a = {} for k, v in pairs(nc:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end
print("NightCampfire attrs", table.concat(a, " "))
for _, d in ipairs(nc:GetDescendants()) do if d:IsA("ProximityPrompt") or d:IsA("Seat") then print("  nc:", d:GetFullName(), d.ClassName) end end
local pa = {} for _, k in ipairs({ "CampfireBoost", "Campers", "AtCampfire", "Sitting", "CampSeat" }) do pa[#pa + 1] = k .. "=" .. tostring(plr:GetAttribute(k)) end
print("player", table.concat(pa, " "))
local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
print("sit", h and h.Sit, h and h.SeatPart and h.SeatPart:GetFullName())
for _, r in ipairs(game:GetService("ReplicatedStorage").Remotes:GetChildren()) do local n = r.Name:lower() if n:find("camp") or n:find("seat") or n:find("night") or n:find("weather") or n:find("sit") then print("remote", r.Name, r.ClassName) end end
