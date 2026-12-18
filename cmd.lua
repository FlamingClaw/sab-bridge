--id:1797554100000
--to:trashgame6o9
local G, LP = getgenv(), game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes
print(B.me, "alive | place", game.PlaceId, "| job", game.JobId:sub(1, 8))
print(B.me, "remotes:", table.concat((function() local t = {} for _, r in ipairs(R:GetChildren()) do t[#t + 1] = r.Name .. ":" .. r.ClassName:sub(1, 4) end return t end)(), " "))
local ok, st = pcall(R.EditStack.InvokeServer, R.EditStack, "State", nil)
print(B.me, "stack ok", ok, "| cap", ok and type(st) == "table" and tostring(st.capacity) or tostring(st):sub(1, 120))
print(B.me, "stack sample", ok and type(st) == "table" and B.ser(st.entries, 2, 4) or "-")
local pets = LP:GetAttribute("PetsData")
print(B.me, "pets", type(pets) == "table" and B.ser(pets, 2, 3) or tostring(pets):sub(1, 120))
print(B.me, "rejoinSame", tostring(G.SAB and G.SAB.PF and G.SAB.PF.rejoinSame))
print(B.me, "held", tostring(LP:GetAttribute("SquishyEquipped")), "| waxSt", tostring(LP:GetAttribute("WaxStations")), "| cash", tostring(LP:FindFirstChild("MoneyValue") and LP.MoneyValue.Value))
