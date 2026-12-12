--id:1797111553889
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local SI = require(RS.Modules.SquishyInfo)
local o = {}
for _, n in ipairs({"MooncakeButter","FruitPopButter","GuavaButter","KiwiButter","FunnelCakeButter"}) do
  local e = SI[n] local f = {}
  for k, v in pairs(e or {}) do if type(v) ~= "table" then f[#f+1] = k .. "=" .. tostring(v) end end
  table.sort(f) o[#o+1] = n .. ": " .. table.concat(f, ",")
end
local a = RS.Remotes.ChristmasAction:InvokeServer("state")
print(B.me, "\n" .. table.concat(o, "\n"), "\nSTATE", HS:JSONEncode(a):sub(1, 1200), "\nluck", tostring(game.Players.LocalPlayer:GetAttribute("LuckMult")), tostring(game.Players.LocalPlayer:GetAttribute("TotalLuck")))
