--id:1794966701572
local B = ...
local SAB = getgenv().SAB
local PF = SAB.PF
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local n = 0 for _ in pairs(PF.watch or {}) do n = n + 1 end
local nb = 0 for _ in pairs(PF.bb or {}) do nb = nb + 1 end
print("watch", PF.watch ~= nil, n, "bb", nb, "Lite", SAB.CFG.Lite, "version?", SAB.VERSION or SAB.S.version)
for _, s in ipairs(plot.WaxStations:GetChildren()) do
  local tg = s:FindFirstChild("SquishyPlaceHolder") and s.SquishyPlaceHolder:FindFirstChild("TimerGui")
  if tg then
    print("st", s.Name, "Enabled", tg.Enabled, "inBB", tostring(PF.bb[tg]), "watched", PF.watch and PF.watch[tg] ~= nil)
  end
end
local tg = plot.WaxStations["16"].SquishyPlaceHolder.TimerGui
tg.Enabled = true
task.wait(0.2)
print("after forcing st16 on:", tg.Enabled)
