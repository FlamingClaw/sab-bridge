--id:1798847150265
--to:o_oFlame3
local C=require(game.ReplicatedStorage.Modules.ClanConfig) local G=require(game.ReplicatedStorage.Modules.GuildWeekly)
print("now",os.time(),"server",workspace:GetServerTimeNow(),"place",game.PlaceVersion,"nyWeek",tostring(C.nyWeek),"weekLength",C.weekLength,"raceEnds",C.raceEnds,"joinCutoff",tostring(C.joinCutoff),"settleGrace",tostring(G.settleGrace or (G.derby and G.derby.settleGrace)))
local w=C.weekOf and C.weekOf(os.time()) print("weekOf now",tostring(w))
for _,k in ipairs({2972,2973,2974,2975}) do print(k,"start",os.date("!%a %d %b %H:%M UTC",C.weekStart(k)),"raceEnd",os.date("!%a %d %b %H:%M UTC",C.raceEndAt(k))) end
