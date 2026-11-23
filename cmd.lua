--id:1795403207804
local ns = workspace.NightSeats
for _, s in ipairs(ns:GetChildren()) do
    local kids = {} for _, k in ipairs(s:GetChildren()) do kids[#kids + 1] = k.ClassName .. ":" .. k.Name end
    local a = {} for k, v in pairs(s:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end
    print(s.Name, s.ClassName, s:IsA("BasePart") and tostring(s.Position) or "", table.concat(kids, ","), table.concat(a, " "))
end
