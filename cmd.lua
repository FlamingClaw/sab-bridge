--id:1796711943275
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local d = SAB.PX.data()
local by = {} local wh = 0 for _, p in ipairs(d.pets or {}) do by[tostring(p.id)] = (p.variant or "") .. p.name if p.name == "StarWhale" then wh = wh + 1 end end
local tm = {} for _, id in pairs(d.equipped or {}) do tm[#tm + 1] = by[tostring(id)] or "?" end
local n = #T.log local L = {} for i = math.max(1, n - 2), n do L[#L + 1] = tostring(T.log[i]):sub(1, 80) end
print(B.me, "whales", wh, "| worn", table.concat(tm, ","), "| roll", LP:GetAttribute("PetRollSpeed"), "inc", LP:GetAttribute("PetIncomeMult"), "| ", table.concat(L, " / "))
