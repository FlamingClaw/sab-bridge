--id:1798203589242
--to:all
local LP = game:GetService("Players").LocalPlayer
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local a = function(k) return tostring(LP:GetAttribute(k)) end
local free = {} local ends = {}
local t = workspace:GetServerTimeNow()
for _, w in ipairs(SAB.TM.list or {}) do ends[#ends + 1] = math.floor((w.ends - t) / 60) end
local k = {} for q, v in pairs(T) do if type(v) == "number" and (tostring(q):lower():find("buy") or tostring(q):lower():find("give") or tostring(q):lower():find("place")) then k[#k + 1] = q .. "=" .. v end end
local O = getgenv().INC_OBS local ob = ""
if O then ob = ("obs %d place %d fin %d "):format(t - O.t0, #O.place, #O.fin) for _, e in ipairs(O.place) do ob = ob .. (" [st%s gb %s/%s ah %s]"):format(e.st.Name, tostring(e.prev), tostring(e.gb), tostring((e.snap or ""):find("AHEAD") ~= nil)) end end
print(B.me, os.date("%H:%M:%S"), "waxing", a("WaxingCount"), "pulls", a("PetPullCount"), "gold", a("GoldenPulls"), "inc", a("IncomePerSecond"), "worn gb", a("PetGlazeBonus"), "SocialInc?", (a("GuildPetGifts"):gsub("\n", "/")), "ends(min)", table.concat(ends, ","), table.concat(k, " "), "fastwax", a("WrapFastWaxEnds"), a("GuildPerkWax"), ob, "money", tostring(LP.leaderstats.Money.Value))
