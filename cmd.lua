--id:1795164707225
local S = getgenv().SABP
local LP = game.Players.LocalPlayer
print("msg:", S.P.msg, "| pulls", S.P.pulls, "bought", S.P.buys, "waxed", S.P.waxes, "helps", S.P.helps, "collects", S.P.collects)
print("cash", LP:GetAttribute("BoardValueMoney"), "income/s", LP:GetAttribute("IncomePerSecond"), "stations", LP:GetAttribute("WaxStations"), "best", LP:GetAttribute("BestRarity"))
local st = S.PASS.st
if st then print("rank", st.rank, "points", st.points, "claimed free", game:GetService("HttpService"):JSONEncode(st.claimed.free)) for _, q in ipairs(st.quests) do print(q.id, q.progress .. "/" .. q.goal, q.done and "done" or "", q.claimed and "claimed" or "") end end
for i = #S.P.log, 1, -1 do print(S.P.log[i]) end
