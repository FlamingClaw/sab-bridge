--id:1797124898240
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local GC = require(RS.Modules.GuildCalls)
local k = {} for a, v in pairs(GC) do if type(v) ~= "table" then k[#k+1] = a .. "=" .. tostring(v) end end
local ce = {} for _, r in ipairs(RS.Remotes:GetChildren()) do if r.Name:find("Clan") then ce[#ce+1] = r.Name .. "(" .. r.ClassName .. ")" end end
print(B.me, table.concat(k, ","), "|", table.concat(ce, ","))
