--id:1795641419497
--to:all
local LP = game:GetService("Players").LocalPlayer
local a = LP:GetAttributes()
local tg = select(2, pcall(function() return game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state") end))
local q = {}
if type(tg) == "table" then for _, x in ipairs(tg.quests or {}) do q[#q+1] = ("%s %d/%d%s"):format(x.id, x.progress or 0, x.goal or 0, x.claimed and " claimed" or (x.done and " DONE" or "")) end end
print(B.me, "v" .. B.version, "job", game.JobId:sub(1,8), "players", #game:GetService("Players"):GetPlayers())
print("pass: rank", type(tg)=="table" and tg.rank, "points", type(tg)=="table" and tg.points, "pro", type(tg)=="table" and tg.pass, "bonusReady", type(tg)=="table" and tg.bonusReady)
print("quests:", table.concat(q, ", "))
print("money", a.Money, "stations", a.WaxStations, "best", a.BestRarity, "AutoRoll pass", a.AutoRoll, "VIP", a.VIP, "FastWax", a.FastWax, "FusePass", a.FusePass)
print("friends with main:", pcall(function() return LP:IsFriendsWith(471277440) end) and LP:IsFriendsWith(471277440))
