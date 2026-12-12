--id:1797102448827
--to:o_oFlame3
local SAB = getgenv().SAB
local AS = workspace:FindFirstChild("AdminShow")
local a = {} if AS then for k, v in pairs(AS:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(v) end end
local kids = {} if AS then for _, c in ipairs(AS:GetChildren()) do kids[#kids+1] = c.Name end end
local ad = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:find("ADMIN") or s:find("GRABBED") or s:find("WAX") then ad[#ad+1] = s:sub(1, 80) end end
local o = {} for i = math.max(1, #ad - 6), #ad do o[#o+1] = ad[i] end
local PG = game.Players.LocalPlayer.PlayerGui
local gtxt = {}
for _, d in ipairs(PG:GetDescendants()) do if d:IsA("TextLabel") and d.Visible and (d.Text:lower():find("goal") ) and #gtxt < 6 then gtxt[#gtxt+1] = d.Text:sub(1, 80) end end
print(B.me, "AS attrs", table.concat(a, ","), "kids", table.concat(kids, ","):sub(1, 300), "\nlog:", table.concat(o, " / "), "\ngoal ui:", table.concat(gtxt, " | "))
