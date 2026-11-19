--id:1795072120486
local B = ...
local LP = game.Players.LocalPlayer
local ns = workspace:FindFirstChild("NightSeats")
print("weather attr", game.ReplicatedStorage:GetAttribute(require(game.ReplicatedStorage.Modules.AdminShowConfig).Show.WeatherAttribute), "NightSeats", ns ~= nil, "campfire", workspace:FindFirstChild("NightCampfire") ~= nil)
local wa = {} for k, v in pairs(game.ReplicatedStorage:GetAttributes()) do wa[#wa+1] = k .. "=" .. tostring(v) end print("RS attrs", table.concat(wa, " "))
if ns then for _, s in ipairs(ns:GetChildren()) do if s:IsA("Seat") then local p = s:FindFirstChildOfClass("ProximityPrompt") print("seat", s.Position, "occupant", s.Occupant and s.Occupant.Parent.Name, "prompt", p and p.Enabled, p and p.ActionText, p and p.MaxActivationDistance, p and p.HoldDuration) end end end
print("me seated", LP.Character.Humanoid.SeatPart, "CampfireBoost", LP:GetAttribute("CampfireBoost"), "CampfireBonus", LP:GetAttribute("CampfireBonus"))
