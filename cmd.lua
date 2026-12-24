--id:1798114788870
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
local d = S.PX.data()
local function a(k) return (tostring(LP:GetAttribute(k)):gsub("\n", " // ")) end
print(B.me, os.date("%H:%M:%S"), "cur", S.TM.current(d), "build", S.FU.buildMsg, "derbyOn", T.derbyTeamOn(), "slots", d.slots)
for i, t in ipairs(d.teams) do local b = {} for _, id in ipairs(t.pets) do for _, p in ipairs(d.pets) do if tostring(p.id) == tostring(id) then b[#b+1] = p.name end end end print("team", i, t.name, table.concat(b, "+")) end
print("gifts", a("GuildPetGifts"), "socWax", a("PetSocialWax"), "incMult", a("PetIncomeMult"), "roll", a("PetRollSpeed"), "inc", a("IncomePerSecond"), "steady", a("SteadyIncomePerSecond"), "camp", a("CampfireBonus"))
local I = S.PX.info()
local have = {} for _, n in ipairs(d.discovered) do have[n] = true end
local miss = {} for _, n in ipairs(I.Order) do if not have[n] then miss[#miss+1] = n end end
print("disc", #d.discovered, "missing", table.concat(miss, ","))
local tk = {} for k, v in pairs(I.EarnedSlot or {}) do tk[#tk+1] = k .. "=" .. tostring(v) end print("EarnedSlot", table.concat(tk, " "), "maxEquipped", I.maxEquipped(LP), "maxOwned", I.maxOwned(LP))
local lg = S.S.lines or S.S.LOG print("Skeys", lg ~= nil)
for k, v in pairs(S.LEARN or {}) do if type(v) == "table" and #v > 5 then print("LEARN", k, #v) end end
