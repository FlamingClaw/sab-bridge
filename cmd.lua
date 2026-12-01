--id:1796148327773
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local out = {}
for _, d in ipairs(RS:GetDescendants()) do if d.Name:lower():find("pantry") then out[#out + 1] = d:GetFullName() .. "(" .. d.ClassName .. ")" end end
for _, d in ipairs(game.Players.LocalPlayer.PlayerGui:GetDescendants()) do if d.Name:lower():find("pantry") and #out < 40 then out[#out + 1] = "GUI " .. d:GetFullName() end end
local p = {} for _, d in ipairs(workspace:GetDescendants()) do if d.Name:lower():find("pantry") and #p < 10 then p[#p + 1] = d:GetFullName() .. "(" .. d.ClassName .. ")" end end
print(B.me, table.concat(out, "\n"), "\nWS:", table.concat(p, ", "))
