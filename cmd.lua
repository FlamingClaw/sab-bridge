--id:1795723863741
--to:FlamedYou2
local RS = game:GetService("ReplicatedStorage")
local H = game:GetService("HttpService")
local SI = require(RS.Modules.SquishyInfo)
local GP = require(RS.Modules.GamepassPerks)
local LP = game.Players.LocalPlayer
local rows = {}
for n, v in pairs(SI) do
  if type(v) == "table" and (v.rarity == "Dotonbori" or v.rarity == "Picnic" or v.rarity == "Sugar Rush") then
    local ok, dur = pcall(GP.getWaxDuration, LP, n)
    if not ok then ok, dur = pcall(GP.getWaxDuration, n, LP) end
    if not ok then ok, dur = pcall(GP.getWaxDuration, n) end
    rows[#rows+1] = { n = n, r = v.rarity, inc = v.income, price = v.price, wax = v.waxTime or v.wax or v.pourTime, dur = ok and dur or nil }
  end
end
table.sort(rows, function(a, b) return (a.inc or 0) > (b.inc or 0) end)
for _, x in ipairs(rows) do print(("%s [%s] income %s price %s wax %s dur %s"):format(x.n, x.r, tostring(x.inc), tostring(x.price), tostring(x.wax), tostring(x.dur))) end
local o, j = pcall(H.JSONEncode, H, SI.SushiButter) print("Sushi", j)
