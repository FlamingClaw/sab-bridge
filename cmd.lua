--id:1794965886683
local B = ...
local SAB = getgenv().SAB
SAB.CFG.Teams = false -- stop the loop while I look
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local st = plot.WaxStations["1"]
print("station 1 attrs:", B.ser(B.attrs(st), 2))
print("server now", workspace:GetServerTimeNow())
local ph = st.SquishyPlaceHolder
for _, c in ipairs(ph:GetChildren()) do print("  child", c.Name, c.ClassName, c:IsA("ProximityPrompt") and ("enabled=" .. tostring(c.Enabled) .. " action=" .. c.ActionText .. " obj=" .. c.ObjectText) or "") end
local fw = ph:FindFirstChild("FinishWaxAttachment") and ph.FinishWaxAttachment:FindFirstChild("FinishWaxPrompt")
print("FinishWaxPrompt:", fw and fw.Enabled, fw and fw.ActionText)
local tl = ph:FindFirstChild("TimerGui") and ph.TimerGui:FindFirstChildWhichIsA("TextLabel", true)
print("timer text:", tl and tl.Text)
local ok, st2 = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
print("stack:", ok and #st2.state.entries, "stored:", ok and st2.state.stored and #st2.state.stored)
for _, s in ipairs(plot.WaxStations:GetChildren()) do
  local e = s:GetAttribute("PourEnd")
  if s:GetAttribute("HasSquishy") then print("  st", s.Name, "PourEnd-now", e and math.floor(e - workspace:GetServerTimeNow()), "PourFull", s:GetAttribute("PourFull")) end
end
