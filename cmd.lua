--id:1795726673882
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local C = SAB.CFG
local ws = SAB.S.plot:FindFirstChild("WaxStations")
local busy = 0 for _, s in ipairs(ws:GetChildren()) do if s:GetAttribute("HasSquishy") then busy = busy + 1 end end
local lines = {}
for _, l in ipairs(SAB.logAll or {}) do local t = type(l) == "table" and (l.t or "") or tostring(l) if t:find("WAXED") or t:find("TEAM ") or t:find("team") or t:find("GLAZ") then lines[#lines+1] = t end end
print(B.me, "mode:", T.mode, "| WaxOk", tostring(C.WaxOk and C.WaxOk.sushi), "| NoWax", tostring(C.NoWax), "| campfire", tostring(C.Campfire), "| busy", busy, "/", game.Players.LocalPlayer:GetAttribute("WaxStations"),
  "| team now", tostring(SAB.TM.current()), "| status", tostring(SAB.S.reason):sub(1, 70), "| AutoRoll", tostring(C.AutoRoll))
for i = math.max(1, #lines - 10), #lines do print("  ", lines[i]:sub(1, 150)) end
