--id:1797124883186
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("QuickCall", true)
local ok, src = pcall(decompile, s)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
local o = {}
for i, l in ipairs(lines) do if l:find("require") or l:find("cooldown") or l:find("Cooldown") or l:find("callSend") or l:find("presets") or l:find("PRESETS") or l:find('id =') then o[#o+1] = i .. ": " .. l:gsub("^%s+", ""):sub(1, 140) end end
local guis = {} for _, g in ipairs(LP.PlayerGui:GetChildren()) do guis[#guis+1] = g.Name .. "(" .. g.ClassName .. (g:IsA("ScreenGui") and ("," .. tostring(g.Enabled)) or "") .. ")" end
local core = {} pcall(function() for _, g in ipairs(game:GetService("CoreGui"):GetChildren()) do core[#core+1] = g.Name end end)
local RS = game:GetService("ReplicatedStorage")
local cc = {} for _, m in ipairs(RS.Modules:GetChildren()) do if m.Name:lower():find("call") then local ok2, v = pcall(require, m) cc[#cc+1] = m.Name .. ": " .. game:GetService("HttpService"):JSONEncode(ok2 and v or {}):sub(1, 1500) end end
print(B.me, "\n" .. table.concat(o, "\n"):sub(1, 1500), "\nPlayerGui:", table.concat(guis, ","), "\nCoreGui:", table.concat(core, ","):sub(1, 400), "\n" .. table.concat(cc, "\n"))
