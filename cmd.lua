--id:1796944989898
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local L = {} for i = 1, #T.log do local s = tostring(T.log[i]) if s:find("BANK") or s:find("Exotic") or s:find("UP:") or s:find("error") then L[#L+1] = s:sub(10, 110) end end
local Cn = T.clan
print(B.me, "lv", tostring(Cn.level), "bank", tostring(Cn.bank and Cn.bank.bank), "need", tostring(T.bankNeed(Cn)), "pts", tostring(Cn.points), "| Best", tostring(SAB.CFG.Best), "| st", tostring(LP:GetAttribute("WaxStations")), "| ", table.concat(L, " / "):sub(1, 500))
