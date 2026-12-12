--id:1797102191848
--to:o_oFlame3
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
pcall(writefile, "SAB/team/pets_off.txt", "admin abuse Dec 12 - the user: pause trading")
if T.tr.active then pcall(function() game:GetService("ReplicatedStorage"):FindFirstChild("TradeRequest", true):InvokeServer("cancel") end) T.tr.active = false end
if not SAB.S.running then SAB.S.running = true end
print(B.me, "pets_off", tostring(isfile and isfile("SAB/team/pets_off.txt")), "running", tostring(SAB.S.running))
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local c = require(RS:FindFirstChild("AdminShowConfig", true))
local function j(v) local ok2, s = pcall(HS.JSONEncode, HS, v) return ok2 and s or tostring(v) end
print("SHOW:", j(c.Show):sub(1, 2500))
print("SNATCHER:", j(c.Snatcher):sub(1, 1500))
print("GLAZES:", j(c.Glazes):sub(1, 800))
