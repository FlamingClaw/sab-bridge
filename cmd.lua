--id:1797102151521
--to:all
local SAB = getgenv().SAB
SAB.CFG.Shower = true
pcall(function() SAB.save() end) pcall(function() SAB.saveCfg() end)
print(B.me, "Shower", tostring(SAB.CFG.Shower))
