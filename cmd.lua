--id:1795641979814
--to:o_oFlame3
local SAB = getgenv().SAB
local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
local div = {}
for n, v in pairs(SI) do if type(v) == "table" and v.rarity == "Divine" then
  local k = n:lower():gsub("butter$", "")
  SAB.CFG.Targets[k] = true; div[#div+1] = n .. "(" .. tostring(v.waxDuration) .. "s)"
end end
SAB.CFG.Targets.sushi = true
SAB.CFG.BestCrate = true
getgenv().SAB_TMP_DIVINE = true
pcall(SAB.IX.compute); pcall(SAB.IX.sync, true)
task.wait(6)
print("divine targets:", table.concat(div, ", "))
print("AutoRollRules now:", game:GetService("Players").LocalPlayer:GetAttribute("AutoRollRules"))
print("AR on:", SAB.AR.isOn())
local L = SAB.logAll for i = math.max(1, #L - 6), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
