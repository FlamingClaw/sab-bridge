--id:1796502756530
--to:FlamedYou2
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local ok, st = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(st) == "table" and (st.data or st) or {}
print(B.me, "on", tostring(LP:GetAttribute("AutoRollOn")), "paused", tostring(LP:GetAttribute("AutoRollPaused")), "stop", tostring(LP:GetAttribute("AutoRollStop")), "rules", tostring(LP:GetAttribute("AutoRollRules")):sub(1, 60), "| derby", tostring(((d.gw or {}).derby or {}).mine), "| status", tostring(SAB.S.reason):sub(1, 70), "| campfire", tostring(SAB.CFG.Campfire))
