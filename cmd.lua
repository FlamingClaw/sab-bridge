--id:1794967015137
local LP = game.Players.LocalPlayer
local ps = LP:FindFirstChild("PlayerScripts")
local ls = ps and ps:FindFirstChild("LocalScript")
local ph = ls and ls:FindFirstChild("PetHandler")
local nm = ph and ph:FindFirstChild("Naming")
print("path", ps ~= nil, ls ~= nil, ph and ph.ClassName, nm and nm.ClassName)
local ok, m = pcall(require, nm)
print("require", ok, type(m), ok and type(m) == "table" and type(m.close), ok and type(m) == "table" and type(m.open))
local g = LP.PlayerGui.MainGui:FindFirstChild("PetNameGui")
print("PetNameGui", g and g.ClassName, g and g.Visible, g and g:FindFirstChild("NameBox", true) and "box ok")
local found = ps and ps:FindFirstChild("Naming", true)
print("recursive find", found and found:GetFullName())
