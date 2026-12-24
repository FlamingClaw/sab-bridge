--id:1798114646744
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local function ser(x, d)
  if type(x) ~= "table" then return tostring(x) end
  if d > 7 then return "<deep>" end
  local ks = {}
  for k in pairs(x) do ks[#ks+1] = k end
  table.sort(ks, function(a,b) if type(a)=="number" and type(b)=="number" then return a<b end return tostring(a) < tostring(b) end)
  local o = {}
  for _, k in ipairs(ks) do o[#o+1] = tostring(k) .. "=" .. ser(x[k], d+1) end
  return "{" .. table.concat(o, ",") .. "}"
end
local d = v and v.data or {}
local me = game.Players.LocalPlayer
if me.Name == "o_oFlame3" then
  for _, k in ipairs({"clan","members","bank","goal","gs","gw","stats","week","weekly","lastWeek","bar","req","note","votes","asks","shop","history","board","hall","invites","islandsSeen","helpedOnce"}) do
    print("## " .. k .. " " .. ser(d[k], 0):sub(1, 9000))
  end
else
  print("bar", ser(d.bar,0), "week", ser(d.week,0), "gwmine", d.gw and d.gw.derby and tostring(d.gw.derby.mine), "shop.daily", ser(d.shop and d.shop.daily,0))
end
local T = getgenv().SAB_TEAM
print("T.g", T and ("bought=%s donated=%s msg=%s"):format(tostring(T.g.bought), tostring(T.bankT.donated), tostring(T.g.msg)))
print("CFG xp", tostring(getgenv().SAB.CFG.GuildXpBuy))
