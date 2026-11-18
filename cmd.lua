--id:1794960769071
local B = ...
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local ws = plot.WaxStations
local now = workspace:GetServerTimeNow()
print("server now", now)
for _, st in ipairs(ws:GetChildren()) do
  local a = B.attrs(st)
  local bits = {}
  for k, v in pairs(a) do bits[#bits+1] = k .. "=" .. tostring(v) end
  table.sort(bits)
  local ph = st:FindFirstChild("SquishyPlaceHolder")
  local kids = {}
  if ph then for _, c in ipairs(ph:GetChildren()) do kids[#kids+1] = c.Name .. ":" .. c.ClassName end end
  local tg = ph and ph:FindFirstChild("TimerGui")
  local tl = tg and tg:FindFirstChildWhichIsA("TextLabel", true)
  print(st.Name, table.concat(bits, " "), "| ph:", table.concat(kids, ","), "| timer:", tl and tl.Text or "-", "| phattrs:", ph and B.ser(B.attrs(ph), 2) or "")
end
-- one busy station in full detail
for _, st in ipairs(ws:GetChildren()) do
  local ph = st:FindFirstChild("SquishyPlaceHolder")
  if ph and ph:FindFirstChild("TimerGui") and ph.TimerGui.Enabled then
    print("== busy station", st.Name) print(B.tree(st, 6, true)) break
  end
end
print("Pouring tagged:", #game:GetService("CollectionService"):GetTagged("Pouring"))
for _, p in ipairs(game:GetService("CollectionService"):GetTagged("Pouring")) do print(" ", p:GetFullName(), B.ser(B.attrs(p), 2)) end
