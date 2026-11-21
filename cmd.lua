--id:1795254234335
local B = ...
local RS = game:GetService("ReplicatedStorage")
local M = RS.Modules
local out = {}
local function p(...) local t = {} for i = 1, select("#", ...) do t[#t + 1] = tostring((select(i, ...))) end out[#out + 1] = table.concat(t, "\t") end
local rem = {}
for _, r in ipairs(RS.Remotes:GetChildren()) do local n = r.Name if n:find("Index") or n:find("Discover") or n:find("Admin") or n:find("Update") or n:find("Event") or n:find("Luck") then rem[#rem + 1] = n .. "(" .. r.ClassName .. ")" end end
p("remotes:", table.concat(rem, " "))
local ok, d = pcall(function() return RS.Remotes.GetSquishiesDiscovered:InvokeServer() end)
local n, sample = 0, {}
if ok and type(d) == "table" then for k, v in pairs(d) do n = n + 1 if n <= 4 then sample[#sample + 1] = tostring(k) .. "=" .. tostring(v) .. ":" .. type(v) end end end
p("discovered ok", ok, "count", n, table.concat(sample, " "))
local SI = require(M.SquishyInfo) local RNG = require(M.SquishyRNG) local AR = require(M.AutoRollRules) local CI = require(M.CrateInfo)
local si, byR = 0, {}
for k, v in pairs(SI) do si = si + 1 byR[v.rarity] = (byR[v.rarity] or 0) + 1 end
local rs = {} for r, c in pairs(byR) do rs[#rs + 1] = r .. "=" .. c end
p("SquishyInfo", si, table.concat(rs, " "))
p("RNG keys", table.concat(RNG.Keys, ","))
p("AR tiers", table.concat(AR.tiers, ","), "crates", table.concat(AR.crates, ","))
for _, c in ipairs(AR.crates) do local e = CI.crates[c] p(" crate", c, e.title, e.rarity, e.price, #e.contents) end
local missing, notinrng = {}, {}
for k, v in pairs(SI) do
  if not (ok and d[k]) then missing[#missing + 1] = k .. "[" .. v.rarity .. "]" end
  if not AR.tierOf[k] then notinrng[#notinrng + 1] = k .. "[" .. v.rarity .. "]" end
end
p("not discovered:", #missing, table.concat(missing, " "))
p("not rollable:", table.concat(notinrng, " "))
local sq = RS.Assets.Squishies:GetChildren() local extra = {}
for _, m in ipairs(sq) do if not SI[m.Name] then extra[#extra + 1] = m.Name end end
p("assets", #sq, "assets not in info:", table.concat(extra, " "))
local UL = require(M.UpdateLog) p("update log top:", UL[1].title, UL[1].date)
local at = {} for k, v in pairs(workspace:GetAttributes()) do at[#at + 1] = k .. "=" .. tostring(v) end p("ws attrs:", table.concat(at, " "))
local at2 = {} for k, v in pairs(RS:GetAttributes()) do at2[#at2 + 1] = k .. "=" .. tostring(v) end p("rs attrs:", table.concat(at2, " "))
local pa = {} for k, v in pairs(game.Players.LocalPlayer:GetAttributes()) do if tostring(k):find("Auto") or tostring(k):find("Index") or tostring(k):find("Luck") then pa[#pa + 1] = k .. "=" .. tostring(v) end end
p("plr attrs:", table.concat(pa, " "))
local mods = {} for _, m in ipairs(M:GetChildren()) do mods[#mods + 1] = m.Name end table.sort(mods) p("modules:", table.concat(mods, " "))
B.post("probe", table.concat(out, "\n"))
print(table.concat(out, "\n"))
