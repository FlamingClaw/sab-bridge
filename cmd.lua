--id:1796526928621
--to:all
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
T.hk.saveAt, T.hk.cleanAt = 0, 0
local ok, e = pcall(T.housekeep)
local txt = readfile("SAB/configs/acct_" .. game.Players.LocalPlayer.Name .. ".txt")
local n = 0 pcall(function() n = #listfiles("SAB/bridge") end)
print(B.me, "housekeep", tostring(ok), tostring(e), "| MemLimit", tostring(SAB.CFG.MemLimit), "| saved:", txt:match("N|MemLimit|%d+"), "| pets saved:", (function() local p = {} for l in txt:gmatch("P|([^\n|]+)|") do p[#p + 1] = l end return table.concat(p, ",") end)(), "| ticks:", (function() local p = {} for l in txt:gmatch("T|([^\n]+)") do p[#p + 1] = l end return table.concat(p, ",") end)(), "| bridge folders left", n)
