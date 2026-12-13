--id:1797125477660
--to:FlamedYou2,GrayHairedFairy,Lightning_God121,PINKYSAYSG,SeatOnMyPickle,YourSeniorPapi,autofarmcash0,trashgame6o9,Trashgame6o9o
-- Rejoin a frozen account into the guild's Islands server (Dec 10).
-- 1) A dead client (remotes hang): TeleportService:Teleport(80959592833753) gets it into a fresh public
--    server (TeleportToPlaceInstance into the Islands job is refused: "Can't join private instance").
-- 2) Then run this on it: the Guild menu's "Go to your Islands" (ClanRequest "guildServerGo") sends it to
--    the guild's Islands server, where the others are. Real's autoexec loads altboot -> CHURN + team.
local RS = game:GetService("ReplicatedStorage")
local ok2, r = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("guildServerGo") end)
print(B.me, "guildServerGo", ok2, type(r) == "table" and game:GetService("HttpService"):JSONEncode(r) or tostring(r))
