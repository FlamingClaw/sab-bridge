--id:1796502104723
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" or seen[t] or d > 4 then return tostring(t) end
  seen[t] = true
  local o = {}
  for k, x in pairs(t) do o[#o + 1] = tostring(k) .. "=" .. (type(x) == "table" and ("{" .. dump(x, d + 1, seen) .. "}") or tostring(x)) end
  table.sort(o) return table.concat(o, " ")
end
local ok, cfg = pcall(require, RS.Modules.AdventConfig)
local ok2, cl = pcall(require, RS.Modules.ChristmasLimiteds)
local okS, src = pcall(decompile, LP.PlayerScripts.LocalScript.AdventHandler)
if okS then writefile("SAB/dec_AdventHandler.txt", src) end
local okS2, src2 = pcall(decompile, LP.PlayerScripts.LocalScript.ChristmasLimitedsHandler)
if okS2 then writefile("SAB/dec_ChristmasLimitedsHandler.txt", src2) end
print(B.me, "ADVENT CFG:", ok and dump(cfg):sub(1, 3500) or tostring(cfg), "\nXMAS LIMITEDS:", ok2 and dump(cl):sub(1, 2000) or tostring(cl), "\nsrc", okS and #src, okS2 and #src2)
