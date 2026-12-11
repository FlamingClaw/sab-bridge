--id:1796955785777
--to:Trashgame6o9o
local RS = game:GetService("ReplicatedStorage")
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local gs = ok and type(st) == "table" and ((st.data or st).gs) or nil
print(B.me, "gs", game:GetService("HttpService"):JSONEncode(gs or {}))
local ok2, r = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("guildServerGo") end)
print(B.me, "guildServerGo", ok2, type(r) == "table" and game:GetService("HttpService"):JSONEncode(r) or tostring(r))
