--id:1796707152815
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM
local SI = require(RS.Modules.SquishyInfo)
local inc = LP:GetAttribute("IncomePerSecond") or LP:GetAttribute("SteadyIncomePerSecond")
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local by = {}
for _, e in ipairs(st.entries or {}) do local r = SI[e.name] and SI[e.name].rarity or "?" local k = tostring(e.name):gsub("Butter$", "") by[k] = (by[k] or 0) + 1 end
local L = {} for k, n in pairs(by) do L[#L + 1] = n .. " " .. k end table.sort(L, function(a, b) return tonumber(a:match("^%d+")) > tonumber(b:match("^%d+")) end)
local okC, cs = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = okC and type(cs) == "table" and (cs.data or cs) or {}
local dd = (d.gw or {}).derby or {}
local heat = {}
local function flat(t, p, o, dep) o = o or {} for k, x in pairs(t or {}) do if type(x) == "table" then if dep < 3 then flat(x, (p or "") .. k .. ".", o, dep + 1) end else o[#o + 1] = (p or "") .. k .. "=" .. tostring(x):sub(1, 24) end end return o end
local hf = flat(dd, "", {}, 0) table.sort(hf)
local F = T.fill or {}
local mv = LP:FindFirstChild("MoneyValue")
print(B.me, "job", game.JobId:sub(1,8), #game.Players:GetPlayers(), "INC", tostring(inc), "| cash", mv and ("%.3g"):format(mv.Value) or "?", "| fill", tostring(F.best) .. "/" .. tostring(F.cap), "| stack", #(st.entries or {}) .. "/" .. tostring(st.capacity), table.concat(L, ", "):sub(1, 260), "| waxing", tostring(LP:GetAttribute("WaxingCount")), B.me == "o_oFlame3" and ("\nDERBY: " .. table.concat(hf, " "):sub(1, 2500)) or "")
