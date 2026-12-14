--id:1797242094337
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local o = {}
for _, m in ipairs(RS.Modules:GetChildren()) do local l = m.Name:lower() if l:find("present") or l:find("gift") or l:find("wrap") or l:find("christmas") or l:find("santa") then o[#o+1] = m.Name end end
local r = {}
for _, m in ipairs(RS.Remotes:GetChildren()) do local l = m.Name:lower() if l:find("present") or l:find("gift") or l:find("wrap") then r[#r+1] = m.Name .. "(" .. m.ClassName .. ")" end end
local LP = game.Players.LocalPlayer
local at = {} for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("present") or l:find("gift") or l:find("wrap") then at[#at+1] = k .. "=" .. tostring(v) end end
print(B.me, "mods:", table.concat(o, ","), "| remotes:", table.concat(r, ","), "| attrs:", table.concat(at, ","))
