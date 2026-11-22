--id:1795359123743
local SAB = getgenv().SAB
for i = math.max(1, #SAB.logAll - 40), #SAB.logAll do local l = SAB.logAll[i] if l:find("ROLL") or l:find("BUY") or l:find("BOUGHT") or l:find("WAXED") then print(l) end end
local plot = SAB.S.plot
for _, n in ipairs({ "RolledSquishy" }) do local h = plot:FindFirstChild(n) print(n, h and h:GetFullName(), h and #h:GetChildren()) end
print("reason", SAB.S.reason)
