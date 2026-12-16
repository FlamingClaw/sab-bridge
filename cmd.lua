--id:1797393047023
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local o = {}
for k, v in pairs(LP:GetAttributes()) do if type(v) == "number" and v > 3600 and v < 1e8 then o[#o+1] = k .. "=" .. v end end
for _, f in ipairs(LP:GetChildren()) do if f:IsA("ValueBase") then o[#o+1] = "child:" .. f.Name .. "=" .. tostring(f.Value) end end
local pg = LP.PlayerGui
for _, d in ipairs(pg:GetDescendants()) do if d:IsA("TextLabel") then local t = d.Text:lower() if t:find("played") or t:find("hours") or t:find("time spent") then o[#o+1] = "gui:" .. d:GetFullName():sub(-60) .. "=" .. d.Text:sub(1, 60) end end end
print(B.me, table.concat(o, " | "):sub(1, 1800))
