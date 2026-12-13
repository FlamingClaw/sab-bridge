--id:1797134618016
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("IslandTravelHandler", true)
local ok, src = pcall(decompile, s)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
local o = {}
for i, l in ipairs(lines) do if l:find("IslandTravel") or l:find("InvokeServer") or l:find("FireServer") or l:find("Full") or l:find("full") or l:find("move") or l:find("Move") then o[#o+1] = i .. ": " .. l:gsub("^%s+", ""):sub(1, 150) end end
print(B.me, #lines, "\n" .. table.concat(o, "\n"):sub(1, 3500))
local r = game:GetService("ReplicatedStorage").Remotes:FindFirstChild("IslandTravel")
print("remote", r and r.ClassName)
