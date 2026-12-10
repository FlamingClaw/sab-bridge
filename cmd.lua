--id:1796944188146
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local ok, s = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local c = d.clan or {}
local pd = SAB and SAB.PX and SAB.PX.data() or {}
local A = LP:GetAttributes()
print(B.me, "place", game.PlaceId, "plrs", #game.Players:GetPlayers(), "island", tostring(A.Island), "| team", tostring(T and T.version), "role", tostring(T and T.role), "| guild", tostring(c.name), tostring(c.tag), "lv", tostring(c.level), "xp", tostring(c.xp), "my rank", tostring(c.rank or c.role or d.role), "| gpts", tostring(d.points), "| pets", #(pd.pets or {}), "/", tostring(pd.maxOwned), "| inc", ("%.3g"):format(A.IncomePerSecond or 0), "cash", ("%.3g"):format(LP.MoneyValue.Value), "| stations", tostring(A.WaxStations), "mm", tostring(A.MoneyMult), "| upmax", tostring(T and T.up and T.up.max))
