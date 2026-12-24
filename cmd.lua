--id:1798113545570
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv()
local SAB,T=G.SAB,G.SAB_TEAM
local function s(f) local ok,v=pcall(f) return ok and tostring(v) or "?" end
print(B.me,"loaded",s(function() return game:IsLoaded() end),"| team v"..s(function() return T.version end),"| server",s(function() return T.serverKind() end),"| running",s(function() return SAB.S.running end),"| status",s(function() return SAB.S.reason end):sub(1,60),"| mem",s(function() return math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()) end),"| uptime s",s(function() return math.floor(workspace.DistributedGameTime) end),"| job",game.JobId:sub(1,8),"| place",game.PlaceId)
local n={} for _,p in ipairs(game.Players:GetPlayers()) do n[#n+1]=p.Name end
print("players",#n,table.concat(n,","))
