--id:1796903016541
--to:all
local RS = game.ReplicatedStorage
local LP = game.Players.LocalPlayer
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local by, gl, ng = {}, {}, 0
for _, e in ipairs(st.entries or {}) do
  local k = tostring(e.name):gsub("Butter$", "") by[k] = (by[k] or 0) + 1
  if e.glaze and e.glaze ~= "" then gl[e.glaze] = (gl[e.glaze] or 0) + 1 ng = ng + 1 end
end
local L = {} for k, n in pairs(by) do L[#L+1] = n .. " " .. k end table.sort(L, function(a, b) return tonumber(a:match("^%d+")) > tonumber(b:match("^%d+")) end)
local G = {} for k, n in pairs(gl) do G[#G+1] = n .. " " .. k end table.sort(G)
local A = LP:GetAttributes()
local okC, cs = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = okC and type(cs) == "table" and (cs.data or cs) or {}
local dd = (d.gw or {}).derby or {}
local extra = ""
if B.me == "o_oFlame3" then
  local sl = {}
  for i, s in ipairs(dd.standings or {}) do if type(s) == "table" then sl[#sl+1] = i .. ". " .. tostring(s.name or s.n or s.tag) .. " " .. tostring(s.score or s.s or s.points) end end
  local fl = {} for i, f in ipairs(dd.flags or {}) do fl[#fl+1] = type(f) == "table" and (tostring(f.at or f.need or f.points) .. ":" .. tostring(f.got or f.done or f.reached)) or tostring(f) end
  extra = ("\nDERBY guild=%s score=%s league=%s heat=%s crown=%s endsAt=%s racers=%s | standings: %s | flags: %s"):format(tostring((d.clan or {}).name), tostring(dd.score), tostring(dd.league), tostring(dd.heat), tostring(dd.crown), tostring(dd.endsAt), tostring(dd.racers), table.concat(sl, "; "):sub(1, 600), table.concat(fl, ","))
end
print(B.me, ("inc %.4g steady %.4g cash %.4g"):format(A.IncomePerSecond or 0, A.SteadyIncomePerSecond or 0, LP.MoneyValue.Value),
  "| stack", #(st.entries or {}) .. "/" .. tostring(st.capacity), table.concat(L, ", "):sub(1, 120), "| glazed", ng, table.concat(G, ", "),
  "| mult: money x" .. tostring(A.MoneyMult), "pet x" .. tostring(A.PetIncomeMult), "friend +" .. tostring(A.FriendBoost) .. "%", "guild +" .. tostring((A.GuildUpMoney or 0) * 100) .. "%", "daily x" .. tostring(A.DailyBoostMult) .. " ends " .. tostring(A.DailyBoostEndsAt), "camp " .. tostring(A.CampfireBoost),
  "| derby", tostring(dd.mine), "| gpts", tostring(d.points), "| tasks reset", tostring((d.tasks or {}).resetsAt), extra)
