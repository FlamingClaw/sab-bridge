--id:1798203538798
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local mg=LP.PlayerGui.MainGui local g=mg:FindFirstChild("PresentOpenGui") local was=g and g.Visible
if was and (LP:GetAttribute("PresentsFree") or 0)<=0 then firesignal(g.ExitButton.Activated) end task.wait(1.5)
local vis={} for _,c in ipairs(mg:GetChildren()) do if c:IsA("GuiObject") and c.Visible then vis[#vis+1]=c.Name end end
print(B.me,"panel was",tostring(was),"now",tostring(g and g.Visible),"MainGui on",tostring(mg.Enabled),"open:",table.concat(vis,","):sub(1,260))
