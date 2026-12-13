--id:1797126847729
--to:FlamedYou2,trashgame6o9,YourSeniorPapi
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local L = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if (s:find("OPENED") or s:find("crate") or s:find("Crate")) and s:sub(1, 5) >= "19:5" then L[#L+1] = s:sub(1, 80) end end
local o = {} for i = math.max(1, #L - 3), #L do o[#o+1] = L[i] end
local CR = SAB.CRATE
local tk = {} for k, v in pairs(SAB.CFG.CrateTicks or SAB.CFG.Crates or {}) do if v == true then tk[#tk+1] = tostring(k) end end
print(B.me, "CRATE on", tostring(CR.on), "waiting", tostring(CR.waiting), "title", tostring(CR.title), "Crates cfg", tostring(SAB.CFG.Crates), "reason", tostring(SAB.S.reason):sub(1, 70), "|", table.concat(o, " / "))
