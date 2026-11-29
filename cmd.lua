--id:1795986560392
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local room, total, whales = T.mainRoomOf(getgenv().SAB.PX.data())
print(B.me, "main cap", T.MAIN_CAP, "| pets", total, "whales", whales, "| room for others", room)
