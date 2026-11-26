--id:1795717048953
--to:all
local r = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction
local ok, st = pcall(r.InvokeServer, r, "state")
local H = game:GetService("HttpService")
local cl = st.claimed and st.claimed.free or {}
local c = {} for k in pairs(cl) do c[#c+1] = tostring(k) end table.sort(c, function(a,b) return tonumber(a) < tonumber(b) end)
local keys = {} for k in pairs(st) do keys[#keys+1] = k end table.sort(keys)
print(B.me, "rank", st.rank, "points", st.points, "ready", game.Players.LocalPlayer:GetAttribute("ThanksgivingReady"), "| claimed:", table.concat(c, ","), "| held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")))
if B.me == "FlamedYou2" then
  print("keys", table.concat(keys, ","))
  for _, k in ipairs(keys) do if k ~= "quests" and k ~= "claimed" then local o, j = pcall(H.JSONEncode, H, st[k]) print(k, (o and j or tostring(st[k])):sub(1, 600)) end end
end
