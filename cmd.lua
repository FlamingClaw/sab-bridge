--id:1795984041015
--to:all
-- live: STOP 3D shows black (CHURN v31 PF.blackOn), until the next CHURN load
local SAB = getgenv().SAB
local PF, CFG = SAB.PF, SAB.CFG
local plr = game.Players.LocalPlayer
CFG.RenderBlack = true
PF.MINE = PF.MINE or {}
PF.MINE.SABBlack = true
function PF.blackOn(on)
  local pgui = plr:FindFirstChildOfClass("PlayerGui")
  local g = pgui and pgui:FindFirstChild("SABBlack")
  if not on then if g then g:Destroy() end return end
  if g then return end
  g = Instance.new("ScreenGui")
  g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder = "SABBlack", false, true, -1000
  local f = Instance.new("Frame")
  f.Name, f.Size, f.BorderSizePixel = "Black", UDim2.fromScale(1, 1), 0
  f.BackgroundColor3, f.BackgroundTransparency = Color3.new(0, 0, 0), 0
  f.Parent = g
  g.Parent = pgui
end
function PF.render(off)
  CFG.NoRender = off
  pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(not off) end)
  pcall(PF.blackOn, off and CFG.RenderBlack ~= false)
end
if not PF._blackRestore then
  local r = PF.restoreAll
  PF._blackRestore = r
  PF.restoreAll = function(...) pcall(PF.blackOn, false) return r(...) end
end
if CFG.NoRender then PF.render(true) end
local g = plr.PlayerGui:FindFirstChild("SABBlack")
print(B.me, "STOP 3D", tostring(CFG.NoRender), "| black screen", tostring(g ~= nil), "| enabled", tostring(g and g.Enabled))
local g2 = plr.PlayerGui:FindFirstChild("SABBlack")
if g2 then g2.DisplayOrder = -1000 end
print(B.me, "black DisplayOrder", g2 and g2.DisplayOrder)
