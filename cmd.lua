--id:1797134579606
--to:all
local LP = game.Players.LocalPlayer local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local ns = {} for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "NightSeats" then local p = d:IsA("Model") and d:GetPivot().Position or (d:IsA("BasePart") and d.Position) ns[#ns+1] = d:GetFullName():sub(-40) .. "@" .. (p and (math.floor(p.X) .. "," .. math.floor(p.Z)) or "?") .. " seats " .. #d:GetChildren() end end
local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
local seat = hum and hum.SeatPart
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local a = {} for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("camp") or l:find("fire") or l:find("night") then a[#a+1] = k .. "=" .. tostring(v) end end
print(B.me, "island", tostring(LP:GetAttribute("Island")), "pos", hrp and (math.floor(hrp.Position.X) .. "," .. math.floor(hrp.Position.Z)) or "-", "seat", tostring(seat and seat:GetFullName():sub(-40)), "camp", tostring(T.campFirst), "CFG", tostring(SAB.CFG.Campfire), "| NightSeats:", table.concat(ns, " ; "), "| attrs", table.concat(a, ","), "| reason", tostring(SAB.S.reason):sub(1, 60))
