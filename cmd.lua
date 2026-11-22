--id:1795358571882
local pg = game.Players.LocalPlayer.PlayerGui
local rows = {}
local function cnt(o) local n = 0 for _ in ipairs(o:GetDescendants()) do n = n + 1 end return n end
for _, g in ipairs(pg:GetChildren()) do
  local n = cnt(g)
  rows[#rows + 1] = { g.Name .. "(" .. g.ClassName .. (g:IsA("ScreenGui") and (g.Enabled and ",on" or ",off") or "") .. ")", n }
  if n > 3000 then
    for _, c in ipairs(g:GetChildren()) do local m = cnt(c) if m > 1500 then rows[#rows + 1] = { "   " .. g.Name .. "." .. c.Name .. (c:IsA("GuiObject") and (c.Visible and " vis" or " hid") or ""), m }
      for _, c2 in ipairs(c:GetChildren()) do local m2 = cnt(c2) if m2 > 1500 then rows[#rows + 1] = { "      ." .. c2.Name .. (c2:IsA("GuiObject") and (c2.Visible and " vis" or " hid") or ""), m2 } end end end end
  end
end
table.sort(rows, function(a, b) return a[2] > b[2] end)
for i = 1, math.min(#rows, 30) do print(rows[i][2], rows[i][1]) end
local SAB = getgenv().SAB
print("PF.fps raw", SAB.PF.fps, "| frames counter?", SAB.PF.frames)
local t0, f = os.clock(), 0
local c = game:GetService("RunService").RenderStepped:Connect(function() f = f + 1 end)
task.wait(3) c:Disconnect() print("measured fps", f / (os.clock() - t0))
