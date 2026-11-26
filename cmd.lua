--id:1795688313455
--to:trashgame6o9
local SAB = getgenv().SAB
local L = SAB.logAll
local nb, rf, rb = 0, 0, 0
for _, l in ipairs(L) do local t = typeof(l) == "table" and (l.t or "") or tostring(l)
  if t:find("not buying") then nb = nb + 1 end if t:find("BUY REFUSED") then rf = rf + 1 end if t:find("ROBUX PROMPT") then rb = rb + 1 end end
print(B.me, "log lines", #L, "| 'not buying'", nb, "| BUY REFUSED", rf, "| ROBUX logged", rb, "| hidPurchaseApp", SAB.S.hidPurchaseApp, "| reason", SAB.S.reason)
for i = math.max(1, #L - 6), #L do print("  ", typeof(L[i])=="table" and (L[i].t or "") or L[i]) end
local ok, body = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/FlamingClaw/sab-farm/91612035e920e228730138b99b9cb5bed823e3a5/SAB_Farm.lua")
print("fetch new build:", ok, ok and #body or body)
local f, e = loadstring(ok and body or "")
print("compiles:", f ~= nil, e)
