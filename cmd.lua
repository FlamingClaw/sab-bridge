--id:1795359187058
local pg = game.Players.LocalPlayer.PlayerGui
local cg = game:GetService("CoreGui")
local function has(p, n) local ok, v = pcall(function() return p:FindFirstChild(n) end) return ok and v ~= nil end
print("SABFarmGui in PlayerGui", has(pg, "SABFarmGui"), "| in CoreGui", has(cg, "SABFarmGui"), "| gethui", pcall(function() return gethui():FindFirstChild("SABFarmGui") ~= nil end))
print("SAB alive", getgenv().SAB and getgenv().SAB.S.alive, "| SABPETS", getgenv().SABPETS ~= nil, "| SABP", getgenv().SABP ~= nil)
