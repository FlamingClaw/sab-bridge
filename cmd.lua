--id:1795986033141
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local HS = game:GetService("HttpService")
local e = T.econ
local out = {}
for who, ids in pairs(e and e.move or {}) do
  local pl = game.Players:FindFirstChild(who)
  local ok, d = pcall(function() return HS:JSONDecode(pl:GetAttribute("PetsData")) end)
  local by = {} for _, p in ipairs(ok and d.pets or {}) do by[tostring(p.id)] = p end
  local l = {} for _, id in ipairs(ids) do local p = by[tostring(id)] l[#l + 1] = p and ((p.variant ~= "" and p.variant .. " " or "") .. p.name) or id end
  out[#out + 1] = who .. ": " .. table.concat(l, ", ")
end
local d = getgenv().SAB.PX.data()
local c = {}
for _, p in ipairs(d.pets or {}) do if p.variant == "Huge" and T.isHigh(p.name) then c[p.name] = (c[p.name] or 0) + 1 end end
local cl = {} for n, k in pairs(c) do cl[#cl + 1] = n .. "=" .. k end table.sort(cl)
local ar = #(d.arriving or {})
local sl = {}
for who, ids in pairs(e and e.sell or {}) do sl[#sl + 1] = who .. ":" .. #ids end
local sn = {} for k, v in pairs(e and e.sellNames or {}) do sn[#sn + 1] = v .. "x " .. k end
print(B.me, "moves ->", table.concat(out, " | "), "|| main Exotic Huges:", table.concat(cl, ","), "arriving", ar, "|| sells:", table.concat(sn, ", "))
