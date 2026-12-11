--id:1796956157687
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local function j(v) local ok, s = pcall(HS.JSONEncode, HS, v) return ok and s or tostring(v) end
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and (st.data or st) or {}
local ks = {} for k, v in pairs(d) do ks[#ks+1] = k .. "(" .. #j(v) .. ")" end table.sort(ks)
print("KEYS", table.concat(ks, ","))
for _, k in ipairs({"gs","week","weekly","stats","rank","board","hall","goal","times"}) do if d[k] ~= nil then print("D." .. k, j(d[k]):sub(1, 700)) end end
local c = d.clan or {}
print("CLAN", j({level=c.level, xp=c.xp, times1=c.times1, count=c.count, perks=c.perks}))
local ok2, r = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("joinable") end)
print("JOINABLE", j(r):sub(1, 1500))
