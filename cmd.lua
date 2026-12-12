--id:1797111821229
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local ul = require(RS.Modules.UpdateLog)
local list = ul.entries or ul
local n = #list
local last = list[n]
print(B.me, "n", n, "first title", tostring(list[1] and list[1].title), "last title", tostring(last and last.title))
for _, e in ipairs({list[1], last}) do print(HS:JSONEncode(e):sub(1, 1500)) end
print("BuildVersion", RS:GetAttribute("BuildVersion"), "mods", #RS.Modules:GetChildren(), "rem", #RS.Remotes:GetChildren())
