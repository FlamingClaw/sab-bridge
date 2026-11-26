--id:1795688296115
--to:trashgame6o9
local S = {}
local ok, err = pcall(function()
  local cg = game:GetService("CoreGui")
  local function hide(g)
    if g and g.Name == "PurchasePromptApp" and g:IsA("ScreenGui") and g.Enabled then g.Enabled = false S.hid = g end
  end
  local pp = cg:FindFirstChild("PurchasePromptApp")
  pp.Enabled = true
  hide(pp)
end)
print(B.me, "ok", ok, err, "hid", S.hid)
-- is the guard function even reaching that point in CHURN? look for the closer connections
local NR = getgenv().SAB_NOROBUX
print("guard n", NR and NR.n)
