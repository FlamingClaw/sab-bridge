--id:1795712769483
--to:FlamedYou2
local mg = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("MainGui")
for _, n in ipairs({ "GiftRevealGui", "GiftThanksGui", "TradeResultGui", "TradeGui", "ClanPopupGui" }) do
  local g = mg and mg:FindFirstChild(n)
  if g then
    local kids = {} for _, c in ipairs(g:GetChildren()) do kids[#kids+1] = c.Name .. ":" .. c.ClassName end
    print(n, g.ClassName, "Visible", g:IsA("GuiObject") and g.Visible or (g:IsA("LayerCollector") and g.Enabled), "| kids:", table.concat(kids, ", "))
    for _, d in ipairs(g:GetDescendants()) do if d:IsA("GuiButton") then print("   button", d:GetFullName():gsub("^.-MainGui%.", "")) end end
  end
end
local T = getgenv().SAB_TEAM
print("trade active", T.tr.active, T.tr.role, "since", T.tr.since and math.floor(os.clock() - T.tr.since))
