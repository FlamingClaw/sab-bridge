--id:1797111598629
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("ShopTab", true)
local ok, src = pcall(decompile, s)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
local o = {}
for i, l in ipairs(lines) do if l:find("prizeAt") or l:find("SnowflakesTotal") or l:find("Snowflakes\"") or l:find("u46 =") or l:find("maxQuantity") then o[#o+1] = i .. ": " .. l:gsub("^%s+", ""):sub(1, 150) end end
for i = 340, 358 do o[#o+1] = i .. "| " .. (lines[i] or ""):gsub("^%s+", ""):sub(1, 150) end
print(B.me, "\n" .. table.concat(o, "\n"), "\nattrs", LP:GetAttribute("Snowflakes"), LP:GetAttribute("SnowflakesTotal"))
