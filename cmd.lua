--id:1798203788057
--to:o_oFlame3,trashgame6o9,FlamedYou2
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local a = function(k) return tostring(LP:GetAttribute(k)) end
local w = {} for k, v in pairs(workspace:GetAttributes()) do if tostring(k):find("eather") then w[#w + 1] = k .. "=" .. tostring(v):sub(1, 120) end end
for k, v in pairs(RS:GetAttributes()) do if tostring(k):find("eather") then w[#w + 1] = "RS." .. k .. "=" .. tostring(v):sub(1, 160) end end
local s = ""
if B.me == "trashgame6o9" then local ok, d = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) d = ok and d.data or {} local function ser(v, n) if type(v) ~= "table" then return tostring(v) end if n > 3 then return ".." end local p = {} for k, x in pairs(v) do p[#p + 1] = tostring(k) .. "=" .. ser(x, n + 1) end table.sort(p) return "{" .. table.concat(p, ",") .. "}" end s = "\nWEEK " .. ser(d.week, 0):sub(1, 2500) .. "\nSTATS " .. ser(d.stats, 0):sub(1, 1500) .. "\nLAST " .. ser(d.lastWeek, 0):sub(1, 600) end
print(B.me, os.date("%H:%M:%S"), "inc", a("IncomePerSecond"), "steady", a("SteadyIncomePerSecond"), "camp", a("CampfireBoost"), "boost", a("DailyBoostEndsAt"), "snow", a("WrapSnowDayEnds"), "pet", a("PetIncomeMult"), "t", workspace:GetServerTimeNow(), table.concat(w, " "), s)
