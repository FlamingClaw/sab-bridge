--id:1797299508801
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local function dump(t, depth)
  if type(t) ~= "table" then return tostring(t) end
  if depth > 2 then return "{..}" end
  local o, n = {}, 0
  for k, v in pairs(t) do n = n + 1 if n > 14 then o[#o+1] = "..." break end o[#o+1] = tostring(k) .. "=" .. dump(v, depth + 1) end
  return "{" .. table.concat(o, ",") .. "}"
end
print(B.me, "BOARD", dump(d.board, 0):sub(1, 1500), "\nHALL", dump(d.hall, 0):sub(1, 600), "\nclan", d.clan and d.clan.name, "flags", dump(d.gw.derby.flags, 0))
