--id:1797279657165
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o,o_oFlame3
local r = game.ReplicatedStorage.Remotes.EditStack
local ok, v = pcall(function() return r:InvokeServer("State", nil) end)
local st = ok and v and v.state
local c = {}
for _, e in ipairs(st.entries) do local k = tostring(e.name):gsub("Butter$", "") .. ((e.glaze or "") ~= "" and ("+" .. e.glaze) or "") c[k] = (c[k] or 0) + 1 end
local a = {} for k, n in pairs(c) do a[#a+1] = {k, n} end table.sort(a, function(x, y) return x[2] > y[2] end)
local o = {} for _, x in ipairs(a) do o[#o+1] = x[1] .. " " .. x[2] end
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local need = {} for k in pairs(type(SAB.IX.need) == "function" and (SAB.IX.need() or {}) or (SAB.IX.needs or {})) do need[#need+1] = k end
local tg = {} for k, v in pairs(SAB.CFG.Targets or {}) do if v then tg[#tg+1] = k end end
print(B.me, "held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")), "| targets:", table.concat(tg, ","), "| STACK:", table.concat(o, ", "))
