--id:1797102432915
--to:o_oFlame3
local o = {}
for _, d in ipairs(workspace:GetDescendants()) do
  if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
    local p = d:GetFullName()
    if not p:find("Plots%.") then o[#o+1] = p:sub(-80) .. (d:IsA("ProximityPrompt") and (" [" .. d.ActionText .. "/" .. d.ObjectText .. "," .. tostring(d.Enabled) .. "]") or " [click]") end
  end
end
local A = game:GetService("ReplicatedStorage").AdminAbuseClient
local g = {} for k, v in pairs(game:GetService("ReplicatedStorage"):GetAttributes()) do if k:find("Goal") or k:find("Admin") then g[#g+1] = k .. "=" .. tostring(v) end end table.sort(g)
print(B.me, #o, "\n" .. table.concat(o, "\n"):sub(1, 2500), "\nRS goal/admin:", table.concat(g, ","):sub(1, 900))
