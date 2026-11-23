--id:1795410559488
local r = game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State")
local HS = game:GetService("HttpService")
local function shape(t, d)
    if type(t) ~= "table" then return type(t) end
    local ks = {}
    for k, v in pairs(t) do if #ks < 12 then ks[#ks + 1] = tostring(k) .. ":" .. (d < 2 and shape(v, d + 1) or type(v)) end end
    return "{" .. table.concat(ks, ", ") .. "}"
end
print(shape(r, 0))
local SAB = getgenv().SAB
print("IX.stackMin", SAB.IX.stackMin, "stackFull", SAB.IX.stackFull)
