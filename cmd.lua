--id:1795977389965
--to:all
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local data = ok and type(st) == "table" and (st.data or st) or {}
local c = data.clan or {}
local gw = data.gw or {}
local dd = gw.derby or {}
print(B.me, "in", tostring(data.inClan), "guild", tostring(c.name), "[" .. tostring(c.tag) .. "]", "members", tostring(c.count) .. "/" .. tostring(c.max), "role", tostring(c.myRole), "| derbyOn", tostring(gw.derbyOn), "startsAt", tostring(gw.startsAt), "league", tostring(dd.leagueName), "mine", tostring(dd.mine), "cap", tostring(dd.cap), "| now", os.time())
if B.me == "o_oFlame3" then
  local src = ""
  local s = LP.PlayerScripts:FindFirstChild("DerbyPage", true)
  if s and type(decompile) == "function" then
    local ok2, r = pcall(decompile, s)
    src = ok2 and tostring(r) or ("decompile failed: " .. tostring(r))
  else
    src = "no decompile (" .. tostring(type(decompile)) .. ")"
  end
  pcall(writefile, "SAB/derbypage.txt", src)
  print("DerbyPage source", #src, "chars:", src:sub(1, 200))
end
