--id:1797124936660
--to:PINKYSAYSG,o_oFlame3
local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local function vis(root) local n = 0 for _, d in ipairs(root:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then n = n + 1 end end return n end
local o = {}
for _, g in ipairs(LP.PlayerGui:GetChildren()) do local n = vis(g) if n > 100 then o[#o+1] = g.Name .. "=" .. n .. (g:IsA("LayerCollector") and (g.Enabled and "" or "(off)") or "") end end
local mg = LP.PlayerGui:FindFirstChild("MainGui")
local m = {} for _, c in ipairs(mg and mg:GetChildren() or {}) do local n = vis(c) if n > 100 then m[#m+1] = c.Name .. "=" .. n .. ((c:IsA("GuiObject") and not c.Visible) and "(hidden)" or "") end end
local h = {} for _, k in ipairs({"HideBases","HideMine","Calm","Ghost","HideHud","Lite"}) do h[#h+1] = k .. "=" .. tostring(SAB.CFG[k]) end
print(B.me, "top:", table.concat(o, ","), "| MainGui:", table.concat(m, ","), "|", table.concat(h, ","))
