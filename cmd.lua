--id:1797103925795
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("ElfJobsHandler", true)
local ok, src = pcall(decompile, s)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
local o = {}
for _, r in ipairs({{241, 330}}) do for i = r[1], math.min(#lines, r[2]) do o[#o+1] = i .. "| " .. lines[i]:gsub("^%s+", ""):sub(1, 130) end end
print(B.me, "\n" .. table.concat(o, "\n"))
