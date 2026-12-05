--id:1796499511624
--to:all
local T = getgenv().SAB_TEAM
local p = T.pops or {}
local LS = game:GetService("LogService")
local h = LS:GetLogHistory()
local first
for i, e in ipairs(h) do if tostring(e.message):find("stack overflow") then first = i break end end
print(B.me, "pops n", tostring(p.n), "thanks", tostring(p.thanks), "clan", tostring(p.clan), "| firesignal", type(firesignal), "| first overflow msg", tostring(first), "/", #h)
