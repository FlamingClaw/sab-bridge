--id:1795403101432
local SAB = getgenv().SAB
print("CF.msg", SAB.CF.msg, "| Campfire", SAB.CFG.Campfire, "| seated", tostring(SAB.CF.seat), "| busy", SAB.S.busyText)
for i = 1, #SAB.logAll do local l = SAB.logAll[i] if l:lower():find("camp") or l:lower():find("weather") or l:lower():find("fire") then print(l) end end
-- what is in the world for the event
local out = {}
for _, d in ipairs(workspace:GetChildren()) do out[#out + 1] = d.Name .. "(" .. d.ClassName .. ")" end
print("workspace: " .. table.concat(out, " "))
for _, d in ipairs(workspace:GetDescendants()) do
    local n = d.Name:lower()
    if n:find("camp") or n:find("fire") or n:find("log") or (d:IsA("Seat") or d:IsA("VehicleSeat")) then
        if #out < 400 then print("  " .. d:GetFullName() .. " [" .. d.ClassName .. "]") end
    end
end
local rs = game:GetService("ReplicatedStorage")
local a = {} for k, v in pairs(rs:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end
print("RS attrs: " .. table.concat(a, " "):sub(1, 900))
local w = {} for k, v in pairs(workspace:GetAttributes()) do w[#w + 1] = k .. "=" .. tostring(v) end
print("WS attrs: " .. table.concat(w, " "):sub(1, 500))
