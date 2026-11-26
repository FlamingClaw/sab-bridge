--id:1795679828393
--to:o_oFlame3
local t = {} for _, p in ipairs(game:GetService("Players"):GetPlayers()) do t[#t+1] = p.Name end print(table.concat(t, ", ")) local ok, fs = pcall(listfiles, "SAB/team") for _, f in ipairs(ok and fs or {}) do print(f) end
