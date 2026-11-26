--id:1795716265322
--to:FlamedYou2
local T = getgenv().SAB_TEAM
local n = #T.log
for i = math.max(1, n - 30), n do print(T.log[i]) end
print("idleSince", T.g.idleSince and (os.clock() - T.g.idleSince), "at", T.g.at - os.clock(), "gw", (T.feed.globalWait or 0) - os.clock(), "held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")))
for k, v in pairs(T.clan.left) do print("left", k, v) end
local given = {} for k, v in pairs(T.g.given) do given[#given+1] = k end print("given", table.concat(given, ","))
print("pad", (function() local p = getgenv().SAB.S.plot local m = p and p:FindFirstChild("RolledSquishy") local c = m and m:GetChildren()[1] return c and c.Name end)())
