--id:1796948137455
--to:FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o,trashgame6o9
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local L = {} for i = 1, #T.log do local s = tostring(T.log[i]) if s:find("QUEST") then L[#L+1] = s:sub(10, 100) end end
local tg = 0 for k, v in pairs(SAB.CFG.Targets) do if v then tg = tg + 1 end end
print(B.me, "qs stored", T.qs.stored, "want", T.qs.want, "rank", T.qs.rank, "full", tostring(T.full), "| targets", tg, "| left stack", tostring(T.clan.left.stack), "rare", tostring(T.clan.left.rare), tostring(T.clan.rareRar), "| reason", tostring(SAB.S.reason):sub(1, 60), "|", table.concat(L, " / "))
