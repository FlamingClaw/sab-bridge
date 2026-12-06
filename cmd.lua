--id:1796521471273
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local SI = require(RS.Modules.SquishyInfo)
local fc = SI.FunnelCakeButter or {}
local fk = {} for k, v in pairs(fc) do if type(v) ~= "table" then fk[#fk + 1] = k .. "=" .. tostring(v) end end table.sort(fk)
local a = {} for k, v in pairs(LP:GetAttributes()) do if k:find("^Pet") or k:find("Wax") then if type(v) ~= "string" or #v < 40 then a[#a + 1] = k .. "=" .. tostring(v) end end end table.sort(a)
local L = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:lower():find("team") and (s:lower():find("wax") or s:find("TEAM ")) and not s:find("TEAM PETS") then L[#L + 1] = s:sub(1, 120) end end
local t = {} for i = math.max(1, #L - 12), #L do t[#t + 1] = L[i] end
print(B.me, "FunnelCake:", table.concat(fk, " "), "\nATTRS:", table.concat(a, " "), "\nLOG:\n" .. table.concat(t, "\n"))
