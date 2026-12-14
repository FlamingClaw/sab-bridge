--id:1797241895617
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local dz = (d.gw or {}).derby or {}
local my = 0 for _, p in ipairs(dz.points or {}) do if p.u == LP.UserId then my = p.d or 0 end end
local errs = 0 for _, l in ipairs(T.log) do if l:lower():find("error") then errs = errs + 1 end end
local bf = T.bestFill and select(2, pcall(T.bestFill))
local gscore = dz.score or dz.total or dz.s or (d.clan and d.clan.derby) or "?"
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
print(B.me, "v" .. tostring(T.version), "err", errs, "inc", string.format("%.2e", LP:GetAttribute("IncomePerSecond") or 0),
  "fill", tostring(bf), "dMine", my, "gScore", tostring(gscore), "snow", tostring(LP:GetAttribute("Snowflakes")), "isl", T.curIsland and T.curIsland(),
  "camp", tostring(T.campFirst), "boost", tostring(LP:GetAttribute("CampfireBoost")), "hold", tostring(LP:GetAttribute("SquishyEquipped")),
  "|", tostring(T.mode):sub(1, 70))
