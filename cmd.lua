--id:1795076594901
local B = ...
local SAB = getgenv().SAB
local U = SAB.U
local cam = workspace.CurrentCamera
print("viewport", cam.ViewportSize, "| GuiInset", game:GetService("GuiService"):GetGuiInset())
local gui = U.root and U.root:FindFirstAncestorWhichIsA("ScreenGui")
print("gui", gui and gui:GetFullName(), "IgnoreGuiInset", gui and gui.IgnoreGuiInset)
print("window", U.root.AbsolutePosition, U.root.AbsoluteSize, "visible", U.root.Visible, "hidden flag", SAB.S.hidden)
local sc = U.root:FindFirstChildOfClass("UIScale") print("UIScale", sc and sc.Scale)
local n, tl, tb, fr = 0, 0, 0, 0
for _, d in ipairs(gui:GetDescendants()) do n = n + 1 if d:IsA("TextLabel") then tl = tl + 1 elseif d:IsA("TextButton") or d:IsA("TextBox") then tb = tb + 1 elseif d:IsA("Frame") or d:IsA("ScrollingFrame") then fr = fr + 1 end end
print("gui objects", n, "labels", tl, "buttons", tb, "frames", fr)
for _, c in ipairs(U.root:GetChildren()) do print("  root child", c.Name, c.ClassName, c.AbsoluteSize) end
print("toggle", U.tgRoot.AbsolutePosition, U.tgRoot.AbsoluteSize)
print("touch", game:GetService("UserInputService").TouchEnabled, "fps", SAB.PF.fps, "mem", SAB.PF.mem)
