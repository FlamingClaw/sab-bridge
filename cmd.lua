--id:1797102281128
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local H = LP.PlayerScripts:FindFirstChild("AdminShowHandler", true)
local ok, src = pcall(decompile, H.Shower)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
local o = {}
for _, r in ipairs({{360, 410}, {505, 580}, {730, 760}}) do for i = r[1], math.min(#lines, r[2]) do o[#o+1] = i .. ": " .. lines[i]:gsub("^%s+", ""):sub(1, 130) end o[#o+1] = "----" end
print(B.me, "\n" .. table.concat(o, "\n"))
