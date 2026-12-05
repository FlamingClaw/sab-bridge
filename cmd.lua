--id:1796502618088
--to:FlamedYou2
local RS = game:GetService("ReplicatedStorage")
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(st) == "table" and (st.data or st) or {}
local dd = (d.gw or {}).derby or {}
local LP = game.Players.LocalPlayer
local S = SAB and SAB.S or {}
local pad = "?"
pcall(function() pad = tostring(T and T.padName and T.padName() or "") end)
print(B.me, "mine", tostring(dd.mine), "| t", os.time(), "| running", tostring(S.running), "| AutoRoll", tostring(LP:GetAttribute("AutoRollOn")), tostring(LP:GetAttribute("AutoRoll")), "free", tostring(LP:GetAttribute("AutoRollFree")),
  "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| status", tostring(S.reason):sub(1, 70), "| mode", tostring(T and T.mode):sub(1, 90), "| campfire", tostring(SAB.CFG.Campfire), "| helps", tostring(SAB.CFG.HelpGuild or SAB.CFG.Help), "| self", tostring(T and T.self and T.self.n))
