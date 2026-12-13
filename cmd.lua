--id:1797125342760
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local o = {} for _, s in ipairs(T.peers()) do o[#o+1] = s.name .. "=" .. (s.fresh and "on" or "OFF") end
local pl = {} for _, p in ipairs(game.Players:GetPlayers()) do pl[#pl+1] = p.Name end
print(B.me, "peers", table.concat(o, ","), "| in server:", #pl, table.concat(pl, ","))
