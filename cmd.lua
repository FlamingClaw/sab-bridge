--id:1794967027136
local LP = game.Players.LocalPlayer
local g = LP.PlayerGui.MainGui.PetNameGui
print("before", g.Visible, g:FindFirstChild("Title") and g.Title.Text)
local m = require(LP.PlayerScripts.LocalScript.PetHandler.Naming)
m.close()
task.wait(0.6)
print("after close()", g.Visible, "focused", g:FindFirstChild("NameBox", true):IsFocused())
