--id:1795076817341
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 147378 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 147378 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(6)
local SAB = getgenv().SAB
local U, CFG = SAB.U, SAB.CFG
print("viewport", workspace.CurrentCamera.ViewportSize, "window", U.root.AbsoluteSize, "at", U.root.AbsolutePosition, "farm canvas", U.farm.CanvasSize.Y.Offset)
print("ghost", CFG.Ghost, CFG.GhostHelps, "quick", U.tgGhost.Text, U.tgGhost.AbsolutePosition, U.tgGhost.AbsoluteSize)
local bad = {}
for _, d in ipairs(U.root:GetDescendants()) do
  if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and d.Text ~= "" and not d.TextFits and d.AbsoluteSize.X > 0 then
    local p = d:FindFirstAncestorWhichIsA("ScrollingFrame")
    if p and p.Visible then bad[#bad+1] = ("%s '%s' %s"):format(d.ClassName, d.Text:sub(1, 40):gsub("\n", " "), tostring(d.AbsoluteSize)) end
  end
end
print("text that does not fit on the visible tab:", #bad)
for i = 1, math.min(#bad, 15) do print("  " .. bad[i]) end
local n = 0 for _ in ipairs(U.root:FindFirstAncestorWhichIsA("ScreenGui"):GetDescendants()) do n = n + 1 end
print("gui objects", n, "| fps", SAB.PF.fps)
