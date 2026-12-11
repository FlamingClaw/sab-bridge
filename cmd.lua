--id:1796955731449
--to:Trashgame6o9o
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("IslandTravelHandler", true)
local ok, src = pcall(decompile, s)
local out = {}
if ok then for line in src:gmatch("[^\n]+") do local l = line:lower() if l:find("islandtravel") or l:find("invoke") or l:find("fireserver") or l:find("teleport") or l:find("guild") then out[#out+1] = line:gsub("^%s+", ""):sub(1, 170) end end end
print(B.me, #tostring(src), "\n" .. table.concat(out, "\n"):sub(1, 3500))
local r = game:GetService("ReplicatedStorage").Remotes.IslandTravel
print("IslandTravel class", r.ClassName)
