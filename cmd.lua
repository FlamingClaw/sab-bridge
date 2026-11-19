--id:1795071953150
local B = ...
local LP = game.Players.LocalPlayer
local found = {}
for _, d in ipairs(workspace:GetDescendants()) do
  local n = d.Name:lower()
  if n:find("camp") or n:find("fire") and not d:IsA("Fire") or d:IsA("Seat") or d:IsA("VehicleSeat") then
    if #found < 60 then found[#found+1] = d:GetFullName() .. " [" .. d.ClassName .. "]" end
  end
end
print(table.concat(found, "\n"))
local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
print("sitting", hum and hum.Sit, hum and hum.SeatPart and hum.SeatPart:GetFullName())
local at = {}
for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("camp") or kl:find("fire") or kl:find("event") or kl:find("seat") or kl:find("boost") then at[#at+1] = k .. "=" .. tostring(v) end end
print("player attrs:", table.concat(at, " "))
local wa = {} for k, v in pairs(workspace:GetAttributes()) do wa[#wa+1] = k .. "=" .. tostring(v) end
print("workspace attrs:", table.concat(wa, " "))
local r = {}
for _, x in ipairs(game.ReplicatedStorage:GetDescendants()) do local n = x.Name:lower() if (x:IsA("RemoteEvent") or x:IsA("RemoteFunction") or x:IsA("ModuleScript")) and (n:find("camp") or n:find("fire") or n:find("event") or n:find("stat") or n:find("seat")) then r[#r+1] = x:GetFullName() .. " [" .. x.ClassName .. "]" end end
print("RS:", table.concat(r, "\n"))
local s = {}
for _, x in ipairs(LP.PlayerScripts:GetDescendants()) do local n = x.Name:lower() if n:find("camp") or n:find("fire") or n:find("stat") or n:find("event") then s[#s+1] = x:GetFullName() .. " [" .. x.ClassName .. "]" end end
print("PlayerScripts:", table.concat(s, "\n"))
