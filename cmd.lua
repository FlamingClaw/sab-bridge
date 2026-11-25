--id:1795644849417
--to:PINKYSAYSG
local R = game:GetService("ReplicatedStorage").Remotes.RedeemCode
local r = table.pack(pcall(R.InvokeServer, R, "WAX"))
print(B.me, "again:", B.ser(r, 3))
