--id:1795365774716
local pg = game.Players.LocalPlayer.PlayerGui
local out = {}
local function vis(o) local p = o while p and not p:IsA("LayerCollector") do if p:IsA("GuiObject") and not p.Visible then return false end p = p.Parent end return p and p.Enabled end
for _, g in ipairs(pg:GetChildren()) do
    if g:IsA("LayerCollector") then
        local n, vp, vpv, big = 0, 0, 0, {}
        for _, d in ipairs(g:GetDescendants()) do
            n = n + 1
            if d:IsA("ViewportFrame") then vp = vp + 1 if vis(d) then vpv = vpv + 1 end end
        end
        local shown = {}
        for _, f in ipairs(g:GetChildren()) do if f:IsA("GuiObject") and f.Visible then shown[#shown + 1] = f.Name end end
        out[#out + 1] = ("%s en=%s n=%d viewports=%d (visible %d) shown: %s"):format(g.Name, tostring(g.Enabled), n, vp, vpv, table.concat(shown, ","):sub(1, 150))
    end
end
local c = workspace.CurrentCamera
out[#out + 1] = "camera " .. tostring(c.CameraType) .. " subject " .. tostring(c.CameraSubject) .. " fov " .. c.FieldOfView
out[#out + 1] = "3d on? " .. tostring(pcall(function() return game:GetService("RunService"):IsRunning() end))
print(table.concat(out, "\n"))
