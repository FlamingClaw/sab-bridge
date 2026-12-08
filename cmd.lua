--id:1796707228061
--to:trashgame6o9
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM
local n = #T.log local L = {} for i = math.max(1, n - 4), n do L[#L + 1] = tostring(T.log[i]):sub(1, 90) end
print(B.me, "job", game.JobId:sub(1, 8), "players", #game.Players:GetPlayers(), "inc", ("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0), "cash", ("%.3g"):format(LP.MoneyValue.Value), "fill", tostring(T.fill and T.fill.best), "| ", table.concat(L, " / "))
