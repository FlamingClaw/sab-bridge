--id:1797299521893
--to:o_oFlame3
local o = {}
for _, d in ipairs(workspace:GetDescendants()) do
  if (d:IsA("SurfaceGui") or d:IsA("Model") or d:IsA("Folder")) and (d.Name:lower():find("leader") or d.Name:lower():find("derby") or d.Name:lower():find("board") or d.Name:lower():find("top")) then o[#o+1] = d:GetFullName() end
end
local pg = game.Players.LocalPlayer.PlayerGui
for _, d in ipairs(pg:GetDescendants()) do if d:IsA("GuiObject") and d.Name:lower():find("derby") and #o < 60 then o[#o+1] = "PG:" .. d:GetFullName():sub(1, 120) end end
print(B.me, #o, table.concat(o, "\n"):sub(1, 3000))
