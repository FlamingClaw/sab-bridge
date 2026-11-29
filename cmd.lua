--id:1795984132692
--to:all
local T = getgenv().SAB_TEAM
local l, src = T.shopChoice()
local L = {}
for i = math.max(1, #T.log - 30), #T.log do if tostring(T.log[i]):find("GUILD: bought", 1, true) or tostring(T.log[i]):find("shop said", 1, true) then L[#L + 1] = T.log[i] end end
print(B.me, "in guild", tostring(T.clan.inClan), "| points", tostring(T.clan.points), "| shop choice", table.concat(l, ","), "(" .. src .. ") | buys:", table.concat(L, " / "):sub(1, 400))
