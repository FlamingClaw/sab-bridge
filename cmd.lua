--id:1796955911831
--to:Trashgame6o9o
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local Cn = T.clan
local up = Cn.bank and Cn.bank.up or {}
local u = {} for k, v in pairs(up) do u[#u+1] = k .. "=" .. tostring(v) end
local L = {} for i = 1, #T.log do local s = tostring(T.log[i]) if s:find("BANK") or s:find("GUILD: bought") or s:find("QUEST") then L[#L+1] = s:sub(10, 90) end end
local n = #L local L2 = {} for i = math.max(1, n - 1), n do L2[#L2+1] = L[i] end
print(B.me, ("inc %.3g"):format(LP:GetAttribute("IncomePerSecond") or 0), "fill", tostring(T.fill and T.fill.best), "qs", T.qs.stored, "/", T.qs.want, "held", tostring(LP:GetAttribute("SquishyEquipped")), "| lv", tostring(Cn.level), "xp", tostring(Cn.xp), "/", tostring(Cn.xpTo), "bank", tostring(Cn.bank and Cn.bank.bank), "need", T.bankNeed(Cn), "up", table.concat(u, ","), "pts", tostring(Cn.points), "| quests", Cn.done .. "/" .. Cn.n, "| derby", tostring(Cn.derbyMine), "|", table.concat(L2, " / "))
