--id:1796521550639
--to:all
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local d = SAB.PX and (type(SAB.PX.data) == "function" and SAB.PX.data() or SAB.PX.data)
local byId = {} for _, p in ipairs(d and d.pets or {}) do byId[p.id] = (p.variant ~= "" and p.variant .. " " or "") .. p.name end
local tm = {}
for i, t in pairs(d and d.teams or {}) do local n = {} for _, id in ipairs(type(t) == "table" and (t.pets or t) or {}) do n[#n + 1] = byId[tostring(id)] or tostring(id) end tm[#tm + 1] = tostring(t.name or i) .. "=[" .. table.concat(n, ",") .. "]" end
print(B.me, "FastWax", tostring(LP:GetAttribute("FastWax")), "SuperFastWax", tostring(LP:GetAttribute("SuperFastWax")), "| social", tostring(LP:GetAttribute("PetSocialWax")), "long", tostring(LP:GetAttribute("PetLongWax")), "speed", tostring(LP:GetAttribute("PetWaxSpeed")), "guild", tostring(LP:GetAttribute("GuildUpWax")), "| teams:", table.concat(tm, " "))
