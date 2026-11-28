--id:1795890805056
--to:FlamedYou2,PINKYSAYSG
local NR = getgenv().SAB_NOROBUX or {}
local last = tostring(NR.last)
local id = tonumber(last:match("#(%d+)"))
local info = ""
if id then local ok, i = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(id, Enum.InfoType.Product) end) info = ok and i and (tostring(i.Name) .. " / " .. tostring(i.PriceInRobux) .. " R$") or "?" end
local SAB = getgenv().SAB
local lines = {}
for _, l in ipairs(SAB.logAll or {}) do local t = type(l) == "table" and (l.t or "") or tostring(l) if t:find("ROBUX") then lines[#lines+1] = t end end
print(B.me, "blocked", NR.n, "last", last, info, "| log:", table.concat(lines, " || "):sub(1, 400))
