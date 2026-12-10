--id:1796900841249
--to:Trashgame6o9o,FlamedYou2
local LP = game.Players.LocalPlayer
local a = {}
for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if (l:find("mult") or l:find("income") or l:find("index") or l:find("rebirth") or l:find("money") or l:find("boost") or l:find("friend") or l:find("vip") or l:find("pass")) and type(v) ~= "string" then a[#a+1] = k .. "=" .. tostring(v) end end
table.sort(a)
print(B.me, table.concat(a, " "))
