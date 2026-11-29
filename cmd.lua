--id:1795983900695
--to:all
local SAB = getgenv().SAB
local pg = game.Players.LocalPlayer.PlayerGui
local o = {}
for _, g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") then o[#o + 1] = g.Name .. "=" .. g.DisplayOrder .. (g.Enabled and "" or "(off)") end end
print(B.me, "HideHud", tostring(SAB.CFG.HideHud), "NoRender", tostring(SAB.CFG.NoRender), "| guis:", table.concat(o, ","):sub(1, 700))
