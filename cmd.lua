--id:1796955904574
--to:Trashgame6o9o
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
local errs, churnErr = 0, 0
for _, l in ipairs(T.log) do if l:lower():find("error") then errs = errs + 1 end end
local last = ""
for _, l in ipairs(SAB.logAll or {}) do local t = type(l) == "table" and (l.t or "") or tostring(l) if t:find("ERR") then churnErr = churnErr + 1 last = t end end
local d = SAB.PX.data()
print(B.me, "team v" .. T.version, "| team err", errs, "| CHURN ERR", churnErr, last:sub(1, 80), "| running", tostring(SAB.S.running), "| status:", tostring(SAB.S.reason):sub(1, 60),
  "| pets", #(d.pets or {}) .. "/" .. tostring(d.maxOwned), "| stations", tostring(game.Players.LocalPlayer:GetAttribute("WaxStations")), "| fps", tostring(SAB.PF and math.floor(SAB.PF.fps or 0)), "| mem", tostring(SAB.PF and SAB.PF.mem), "| robux blocked", (G.SAB_NOROBUX or {}).n)
