--id:1796950869964
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local Cn = T.clan
local L = {} for i = 1, #T.log do local s = tostring(T.log[i]) if s:find("BANK") or s:find("PETS") or s:find("QUEST") or s:find("error") then L[#L+1] = s:sub(10, 80) end end
local n = #L local L2 = {} for i = math.max(1, n - 1), n do L2[#L2+1] = L[i] end
print(B.me, "job", game.JobId:sub(1, 8), ("inc %.3g cash %.3g"):format(LP:GetAttribute("IncomePerSecond") or 0, LP.MoneyValue.Value), "fill", tostring(T.fill and T.fill.best), "/", tostring(T.fill and T.fill.cap), "starter", tostring(T.starter), "qs", T.qs.stored, "| lv", tostring(Cn.level), "xp", tostring(Cn.xp), "bank", tostring(Cn.bank and Cn.bank.bank), "| derby", tostring(Cn.derbyMine), "dp", T.dp.pulls, "|", table.concat(L2, " / "))
