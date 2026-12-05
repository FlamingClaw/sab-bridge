--id:1796502130383
--to:o_oFlame3
local s = readfile("SAB/dec_AdventHandler.txt")
local L, i = {}, 0
for line in s:gmatch("[^\n]+") do i = i + 1 if (i >= 170 and i <= 300) then L[#L + 1] = i .. ": " .. line:sub(1, 160) end end
local RS = game:GetService("ReplicatedStorage")
local ok, st = pcall(function() return RS.Remotes.AdventAction:InvokeServer("state") end)
local function dump(t, d) d = d or 0 if type(t) ~= "table" or d > 3 then return tostring(t) end local o = {} for k, x in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. dump(x, d + 1) end table.sort(o) return "{" .. table.concat(o, " ") .. "}" end
print(B.me, "STATE:", ok and dump(st):sub(1, 1500) or tostring(st), "\n" .. table.concat(L, "\n"))
