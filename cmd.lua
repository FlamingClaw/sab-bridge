--id:1794960588377
local B = ...
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
print("plot", plot.Name)
print(B.tree(plot.CrateStand, 5, true))
for _, d in ipairs(plot.CrateStand:GetDescendants()) do
  if d:IsA("ProximityPrompt") then
    print("PROMPT", d:GetFullName(), "Enabled", d.Enabled, "Dist", d.MaxActivationDistance, "LOS", d.RequiresLineOfSight, "Hold", d.HoldDuration, "Action", d.ActionText, "Obj", d.ObjectText)
  end
end
print("SeeCrates", LP:GetAttribute("SeeCrates"))
local a = B.attrs(LP); local keys = {} for k in pairs(a) do keys[#keys+1]=k end table.sort(keys)
local t = {} for _, k in ipairs(keys) do t[#t+1] = k .. "=" .. tostring(a[k]) end
print("== player attributes\n" .. table.concat(t, "\n"))
