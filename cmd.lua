--id:1797102970353
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local SAB = getgenv().SAB
local AS = RS.AdminShow
local a = {} for _, k in ipairs({"GoalOpen","GoalCount","GoalTarget","GoalReward","GoalUntil","MoneyMult","MoneyUntil","WaxMult","WaxUntil","SpeedMult","SpeedUntil","SaleMult","SaleUntil","Weather"}) do a[#a+1] = k .. "=" .. tostring(AS:GetAttribute(k)) end
local ad = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:find("ADMIN") or s:find("GRABBED") then ad[#ad+1] = s:sub(1, 70) end end
local o = {} for i = math.max(1, #ad - 5), #ad do o[#o+1] = ad[i] end
print(B.me, "now", math.floor(workspace:GetServerTimeNow()), table.concat(a, ","), "\n" .. table.concat(o, " / "))
