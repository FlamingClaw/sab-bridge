--id:1796709494957
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local t = {} for k, v in pairs(SAB.CFG.Targets or {}) do if v then t[#t+1] = k end end
local w = {} for _, k in ipairs({ "funnelcake", "dango", "candyapple", "fruitjelly", "toastertart", "blueberrypie", "cookie" }) do w[#w+1] = k .. "=" .. tostring(SAB.IX.want and SAB.IX.want(k)) end
print(B.me, "targets", table.concat(t, ","), "| want", table.concat(w, " "), "| full", tostring(T.full), "drop", tostring(T.dropBest), "bp.held", tostring(T.bp.held), "| free", tostring(game.Players.LocalPlayer:GetAttribute("WaxStations")))
