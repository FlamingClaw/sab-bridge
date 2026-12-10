--id:1796945701170
--to:FlamedYou2
local I = require(game.ReplicatedStorage.Modules.Islands)
local out = {}
for k, v in pairs(I) do
  if type(v) == "table" then local t = {} for kk, vv in pairs(v) do t[#t+1] = tostring(kk) .. "=" .. tostring(vv) end out[#out+1] = k .. "{" .. table.concat(t, " ") .. "}" else out[#out+1] = k .. "=" .. tostring(v) end
end
local g = game.Players:FindFirstChild("GrayHairedFairy")
print(B.me, table.concat(out, " ; "):sub(1, 1500), "| gray island", tostring(g:GetAttribute("Island")))
