--id:1796953270533
--to:o_oFlame3,PINKYSAYSG
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local d = SAB.PX.data()
local byId = {} for _, p in ipairs(d.pets or {}) do byId[tostring(p.id)] = p end
local eq = {} for _, id in ipairs(d.equipped or {}) do local p = byId[tostring(id)] eq[#eq+1] = p and ((p.variant or "") .. " " .. p.name) or tostring(id) end
local a = {} for k, v in pairs(LP:GetAttributes()) do if k:find("^Pet") or k:find("Luck") then a[#a+1] = k .. "=" .. tostring(v) end end table.sort(a)
local cnt = {} for _, p in ipairs(d.pets or {}) do if p.variant == "Huge" then cnt[p.name] = (cnt[p.name] or 0) + 1 end end
local h = {} for k, v in pairs(cnt) do h[#h+1] = k .. "=" .. v end table.sort(h)
print(B.me, "slots", tostring(d.maxEquipped or d.equipSlots or d.slots), "equipped:", table.concat(eq, ", "), "|", table.concat(a, ","), "| Huges:", table.concat(h, ","))
local n = #T.log local L = {} for i = math.max(1, n - 6), n do L[#L+1] = tostring(T.log[i]):sub(1, 140) end print(table.concat(L, "\n"))
