--id:1797561878583
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local n = 0
for _, root in ipairs({ (gethui and gethui()) or nil, game:GetService("CoreGui"), game.Players.LocalPlayer.PlayerGui }) do
  local ok, g = pcall(function() return root:FindFirstChild("SAB_Bridge") end)
  if ok and g then for _, f in ipairs(g:GetChildren()) do if f:IsA("Frame") and f.Size.X.Offset == 250 then f.Visible = false n = n + 1 end end end
end
print("[Bridge] Claude connected (" .. game.Players.LocalPlayer.Name .. ")")
print(B.me, "pill hidden", n)
