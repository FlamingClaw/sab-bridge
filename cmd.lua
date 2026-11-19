--id:1795072028345
local B = ...
local LS = game.Players.LocalPlayer.PlayerScripts.LocalScript
local N = game.ReplicatedStorage.Modules.WeatherConfig.Nighttime
local list = { { N:FindFirstChild("SitPrompts"), "SitPrompts" }, { N:FindFirstChild("Layout"), "Layout" },
  { LS.WeatherHandler.Campers:FindFirstChild("Boost"), "Campers_Boost" }, { LS.WeatherHandler.Campers:FindFirstChild("Prompts"), "Campers_Prompts" } }
for _, c in ipairs(N:GetChildren()) do print("Nighttime child", c.Name, c.ClassName) end
for _, c in ipairs(LS.WeatherHandler.Campers:GetChildren()) do print("Campers child", c.Name, c.ClassName) end
for _, x in ipairs(list) do
  if x[1] then local ok, src = pcall(decompile, x[1]) if ok then B.post("src3_" .. x[2], src) print("ok", x[2], #src) end end
end
local ns = workspace.NightSeats
print(B.tree(ns, 3, true))
local LP = game.Players.LocalPlayer
local hum = LP.Character.Humanoid
print("seat", hum.SeatPart and hum.SeatPart:GetFullName(), "occupant check", hum.SeatPart and hum.SeatPart.Occupant == hum)
local w = hum.SeatPart and hum.SeatPart:FindFirstChild("SeatWeld")
print("seatweld", w and w.ClassName, w and w.Part1 and w.Part1:GetFullName())
print("hrp pos", LP.Character.HumanoidRootPart.Position, "seat pos", hum.SeatPart and hum.SeatPart.Position)
