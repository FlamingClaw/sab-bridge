--id:1795163896472
local SI = require(game.ReplicatedStorage.Modules.SquishyInfo)
for _, n in ipairs({"PecanPieButter", "TurkeyButter"}) do local t = SI[n] local a = {} for k, v in pairs(t or {}) do a[#a+1] = k .. "=" .. tostring(v) end print(n, table.concat(a, " ")) end
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local ws = plot:FindFirstChild("WaxStations") local n, u = 0, 0 for _, s in ipairs(ws and ws:GetChildren() or {}) do n = n + 1 if s:GetAttribute("Unlocked") ~= false and s:FindFirstChild("SquishyPlaceHolder") then u = u + 1 end end
print("stations", n, "usable?", u, "WaxStations attr", LP:GetAttribute("WaxStations"))
local tl = 0 for _, d in ipairs(plot:GetDescendants()) do if d:IsA("ProximityPrompt") then print("prompt", d:GetFullName(), d.ActionText, d.Enabled) tl = tl + 1 if tl > 25 then break end end end
