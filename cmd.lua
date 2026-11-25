--id:1795642499580
--to:PINKYSAYSG
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local MINE = { o_oFlame3 = true, FlamedYou2 = true, PINKYSAYSG = true, Lightning_God121 = true }
for _, p in ipairs(Players:GetPlayers()) do
  if p ~= LP and MINE[p.Name] then
    local ok, f = pcall(function() return LP:IsFriendsWith(p.UserId) end)
    if not (ok and f) then
      local okR, err = pcall(function() LP:RequestFriendship(p) end)
      print("request ->", p.Name, okR and "sent" or ("failed: " .. tostring(err)))
    else print("already friends:", p.Name) end
  end
end
