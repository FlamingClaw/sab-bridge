--id:1798116724631
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer
print(B.me,"v"..T.version,"| bank",T.bankT.msg,"| lvl",T.clan.level,"up",game:GetService("HttpService"):JSONEncode((T.clan.bank or {}).up or {}),"raw",tostring((T.clan.bank or {}).bank),"cap",tostring((T.clan.bank or {}).captain),"pts",T.clan.points,"| dice",LP:GetAttribute("DiceTickets"),T.x11.msg,"| saved",LP:GetAttribute("SavedBoosts"))
for _,l in ipairs(T.log) do if l:find("BANK") or l:find("DICE") or l:find("rror") or l:find("PRESENT") then print("  ",l:sub(1,200)) end end
