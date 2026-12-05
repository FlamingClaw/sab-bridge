--id:1796502611046
--to:FlamedYou2
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local AR = SAB.AR
local L = AR and AR.learned
local a = {} for k, v in pairs(LP:GetAttributes()) do if k:find("AutoRoll") then a[#a + 1] = k .. "=" .. tostring(v):sub(1, 40) end end table.sort(a)
print(B.me, "attrs:", table.concat(a, " "), "| AR learned", tostring(L ~= nil), L and tostring(L.on and #L.on or (L.seq and #L.seq)) or "", "| AR.msg", tostring(AR and AR.msg), "| CFG.AutoRoll", tostring(SAB.CFG.AutoRoll), "| FreeAutoRoll", tostring(game.ReplicatedStorage:GetAttribute("FreeAutoRoll")))
