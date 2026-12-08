--id:1796708682885
--to:FlamedYou2,PINKYSAYSG
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local C, S, HX = SAB.CFG, SAB.S, SAB.HX
local ok, st = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(st) == "table" and (st.data or st) or {}
local dd = (d.gw or {}).derby or {}
local cl = d.clan or {}
print(B.me, "t", os.time(), "mine", tostring(dd.mine), "cap", tostring(dd.cap), "| guild", tostring(cl.name), "| Help", tostring(C.Help), "HelpGuild", tostring(C.HelpGuild), "Ghost", tostring(C.Ghost), tostring(C.GhostHelps), "Camp", tostring(C.Campfire), "Quests", tostring(C.Quests),
  "| HX n", tostring(HX and HX.n), "calls", tostring(HX and HX.calls), "msg", tostring(HX and HX.msg):sub(1, 70), "| rolls", tostring(S.rolls), "placed", tostring(S.placed), "gifts", tostring(T.gifts), "| mem", tostring(SAB.PF and SAB.PF.mem), "| reason", tostring(S.reason):sub(1, 60))
