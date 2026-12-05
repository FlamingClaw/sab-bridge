--id:1796488891101
--to:all
local RS = game:GetService("ReplicatedStorage")
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local data = ok and type(st) == "table" and (st.data or st) or {}
local c = data.clan or {}
local gw = data.gw or {}
local dd = gw.derby or {}
local function flat(t, p, o, d)
  o = o or {} d = d or 0
  for k, v in pairs(t or {}) do
    if type(v) == "table" then if d < 2 then flat(v, (p or "") .. k .. ".", o, d + 1) end
    else o[#o + 1] = (p or "") .. k .. "=" .. tostring(v):sub(1, 30) end
  end
  return o
end
local f = flat(dd) table.sort(f)
print(B.me, "guild", tostring(c.name), "| derbyOn", tostring(gw.derbyOn), "| " .. table.concat(f, " "):sub(1, 1800))
