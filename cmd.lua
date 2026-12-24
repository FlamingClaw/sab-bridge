--id:1798114478302
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local B = getgenv().SAB_BRIDGE or B
local RS = game:GetService("ReplicatedStorage")
local T = getgenv().SAB_TEAM
local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
print(B and B.me, ok, type(v), v and v.ok, os.time(), os.date("%c"))
local seen, out = {}, {}
local function ser(x, d)
  if type(x) ~= "table" then return tostring(x) end
  if d > 7 then return "<deep>" end
  local ks = {}
  for k in pairs(x) do ks[#ks+1] = k end
  table.sort(ks, function(a,b) return tostring(a) < tostring(b) end)
  local o = {}
  for _, k in ipairs(ks) do o[#o+1] = tostring(k) .. "=" .. ser(x[k], d+1) end
  return "{" .. table.concat(o, ",") .. "}"
end
local d = v and v.data or {}
local keys = {}
for k in pairs(d) do keys[#keys+1] = tostring(k) end
table.sort(keys)
print("keys " .. table.concat(keys, ","))
print("points", d.points, "inClan", d.inClan, "placeId", game.PlaceId)
for _, k in ipairs({"clan"}) do local c = d.clan if type(c)=="table" then
  print(("clan %s [%s] id=%s lv=%s xp=%s/%s count=%s role=%s"):format(tostring(c.name),tostring(c.tag),tostring(c.id),tostring(c.level),tostring(c.xp),tostring(c.xpTo),tostring(c.count),tostring(c.myRole))) end end
if d.bank then print("bank", d.bank.bank, "goal", d.bank.goal, "captain", d.bank.captain, "vice", d.bank.vice, "viceOff", d.bank.viceOff, "up", ser(d.bank.up,0), "boosts", ser(d.bank.boosts,0)) end
print("tasks", ser(d.tasks,0))
print("T", T and T.version, T and ser({save=T.guildSave and T.guildSave(), role=T.role, msg=T.bankT and T.bankT.msg},0))
local ss = {}
for k, x in pairs(getgenv()) do if type(k)=="string" and k:match("^SAB_TEAM_") then ss[#ss+1]=k.."="..tostring(x) end end
print("switches", table.concat(ss," "))
if B and B.post then pcall(B.post, "guild_state", ser(d,0)) end
