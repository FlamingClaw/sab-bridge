--id:1795254447602
local RS = game.ReplicatedStorage
local SI = require(RS.Modules.SquishyInfo)
for _, c in ipairs(RS.Assets.ButterProxies:GetChildren()) do if not SI[c.Name] then print("proxy not in info:", c.Name, c.ClassName) for _, d in ipairs(c:GetDescendants()) do print("  ", d.Name, d.ClassName) end end end
local s = {} for _, c in ipairs(RS.Assets.Squishies:GetChildren()) do s[c.Name] = true end
for _, c in ipairs(RS.Assets.ButterProxies:GetChildren()) do if not s[c.Name] then print("proxy w/o squishy asset:", c.Name) end end
