--id:1797103991033
--to:all
local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local lv = SAB.S.plot and SAB.S.plot:FindFirstChild("Lever")
local a = {} if lv then for k, v in pairs(lv:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(v) end end
print(B.me, "player GoldenPulls", tostring(LP:GetAttribute("GoldenPulls")), "PRR", tostring(LP:GetAttribute("PaidRandomRestricted")), "| lever:", table.concat(a, ","))
