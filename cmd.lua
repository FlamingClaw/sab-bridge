--id:1796501942838
--to:all
local SI = require(game.ReplicatedStorage.Modules.SquishyInfo)
local LP = game.Players.LocalPlayer
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local mv = LP:FindFirstChild("MoneyValue")
local IX = SAB.IX
local need = {} for k in pairs(IX.need or {}) do need[#need + 1] = k end table.sort(need)
local wax = {} for k in pairs(IX.waxing or {}) do wax[#wax + 1] = k end table.sort(wax)
local F = T.fill or {}
print(B.me, "cash", mv and ("%.3g"):format(mv.Value) or "?", "| FunnelCake price", ("%.3g"):format(SI.FunnelCakeButter.price or 0), "| BEST", tostring(T.BESTNAME), "fill", tostring(F.best) .. "/" .. tostring(F.cap), "| free", tostring(LP:GetAttribute("WaxStations")), "| missing", table.concat(need, ","), "| waxing", table.concat(wax, ","), "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| mode", tostring(T.mode):sub(1, 100))
