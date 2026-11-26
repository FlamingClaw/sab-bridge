--id:1795688273733
--to:trashgame6o9
local cg = game:GetService("CoreGui")
local pp = cg:FindFirstChild("PurchasePromptApp")
print(B.me, "PurchasePromptApp:", pp and pp.ClassName, pp and pp.Enabled, "| SAB.S.hidPurchaseApp", getgenv().SAB.S.hidPurchaseApp)
local ok, e = pcall(function() pp.Enabled = false end)
task.wait(1)
print("set Enabled=false:", ok, e, "-> now", pp and pp.Enabled)
local kids = {} for _, c in ipairs(cg:GetChildren()) do if c.Name:lower():find("purchase") or c.Name:lower():find("prompt") then kids[#kids+1] = c.Name .. ":" .. c.ClassName end end
print("purchase/prompt guis:", table.concat(kids, ", "))
