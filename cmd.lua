--id:1794965913949
local B = ...
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local st = plot.WaxStations["1"]
local ph = st.SquishyPlaceHolder
local tl = ph.TimerGui:FindFirstChildWhichIsA("TextLabel", true)
local fw = ph.FinishWaxAttachment.FinishWaxPrompt
local last = ""
local t0 = os.clock()
local changes = {}
st.AttributeChanged:Connect(function(a) changes[#changes+1] = string.format("%.0fs attr %s=%s", os.clock() - t0, a, tostring(st:GetAttribute(a))) end)
ph.ChildRemoved:Connect(function(c) changes[#changes+1] = string.format("%.0fs removed %s", os.clock() - t0, c.Name) end)
ph.ChildAdded:Connect(function(c) changes[#changes+1] = string.format("%.0fs added %s", os.clock() - t0, c.Name) end)
local samples = {}
while os.clock() - t0 < 400 do
  local s = string.format("timer=%s has=%s finishPrompt=%s timerGuiOn=%s", tl.Text, tostring(st:GetAttribute("HasSquishy")), tostring(fw.Enabled), tostring(ph.TimerGui.Enabled))
  if s ~= last then samples[#samples+1] = string.format("%.0fs %s (srv %.0f)", os.clock() - t0, s, workspace:GetServerTimeNow() - (st:GetAttribute("PourEnd") or 0)) last = s end
  if not st:GetAttribute("HasSquishy") then task.wait(3) break end
  task.wait(2)
end
print(table.concat(samples, "\n"))
print("-- events") print(table.concat(changes, "\n"))
local ok, s2 = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
local g = 0 if ok then for _, e in ipairs(s2.state.entries) do if e.glaze ~= "" then g = g + 1 end end end
print("stack", ok and #s2.state.entries, "glazed", g)
