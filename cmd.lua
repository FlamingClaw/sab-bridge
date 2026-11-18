--id:1794966629998
local B = ...
local SAB = getgenv().SAB
local S = SAB.S
print("bought", S.bought, "placed", S.placed, "sold", S.sold, "started", S.startedAt or S.t0 or "?", "clock", os.clock())
local n = 0
local lines = {}
for _, l in ipairs(SAB.logAll or {}) do
  local s = type(l) == "table" and (l.t or l[1] or "") or tostring(l)
  if tostring(s):find("WAXED") or tostring(s):find("BOUGHT") or tostring(s):find("bought") then lines[#lines+1] = tostring(s) end
end
print(#lines, "wax/buy lines")
for i = math.max(1, #lines - 40), #lines do print(lines[i]) end
local free, total = 0, 0
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
for _, s in ipairs(plot.WaxStations:GetChildren()) do total = total + 1 if s:GetAttribute("Unlocked") and not s:GetAttribute("HasSquishy") then free = free + 1 end end
print("stations children", total, "free unlocked", free, "attr", LP:GetAttribute("WaxStations"))
