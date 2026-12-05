--id:1796499580051
--to:Lightning_God121
local RunS = game:GetService("RunService")
local function cnt()
  local sm, srcs = 0, {}
  local ok, cs = pcall(getconnections, RunS.RenderStepped)
  for _, c in ipairs(ok and cs or {}) do local ok2, sc = pcall(function() return getfenv(c.Function).script end) if ok2 and sc and sc.Name == "StateManager" then sm = sm + 1 end end
  return sm
end
local a = cnt() task.wait(30) local b = cnt()
-- which game guis are visible (an animating one leaks)
local vis = {}
pcall(function() for _, g in ipairs(game.Players.LocalPlayer.PlayerGui:GetDescendants()) do if g:IsA("GuiObject") and g.Visible and g.Parent and g.Parent:IsA("ScreenGui") then vis[#vis + 1] = g.Parent.Name .. "." .. g.Name end end end)
print(B.me, "StateManager conns", a, "->", b, "in 30 s | top-level visible:", table.concat(vis, ", "):sub(1, 700))
