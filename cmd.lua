--id:1797102178552
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local m = RS:FindFirstChild("AdminShowConfig", true)
local ok, c = pcall(require, m)
local function j(v) local ok2, s = pcall(HS.JSONEncode, HS, v) return ok2 and s or tostring(v) end
local ks = {} if type(c) == "table" then for k, v in pairs(c) do ks[#ks+1] = k .. "(" .. type(v) .. ")" end end
print(B.me, "keys", table.concat(ks, ","))
local scr = c and (c.Scripts or c.scripts or c.Shows or c.shows)
local s2 = type(scr) == "table" and scr.ChristmasPart2
print("CP2:", j(s2):sub(1, 6000))
