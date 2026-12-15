--id:1797299580960
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local ch = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local s = ch and ch:FindFirstChild("Best", true)
local ok, src = pcall(decompile, s)
src = tostring(src)
local o = {}
for line in src:gmatch("[^\n]+") do if line:find("action") or line:find("Derby") or line:find("derby") then o[#o+1] = line:gsub("^%s+", ""):sub(1, 140) end end
print(B.me, s and s:GetFullName(), #src, "\n" .. table.concat(o, "\n"):sub(1, 3000))
