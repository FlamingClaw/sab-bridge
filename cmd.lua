--id:1797127451081
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and (st.data or st) or {}
local gw = d.gw or {}
local dz = gw.derby or {}
local f = {} for k, v in pairs(dz) do if type(v) ~= "table" then f[#f+1] = k .. "=" .. tostring(v) end end table.sort(f)
print(B.me, "now", math.floor(workspace:GetServerTimeNow()), "derby:", table.concat(f, ","))
print("heat", HS:JSONEncode(dz.heat or dz.standings or {}):sub(1, 600))
print("points", HS:JSONEncode(dz.points or {}):sub(1, 500))
local cfg = require(RS.Modules:FindFirstChild("GuildDerbyConfig", true) or RS.Modules:FindFirstChild("DerbyConfig", true))
print("cfg pts", HS:JSONEncode(cfg.points or cfg.Points or {}):sub(1, 600))
