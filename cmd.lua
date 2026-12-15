--id:1797299541489
--to:o_oFlame3
local R = game.ReplicatedStorage.Remotes.ClanRequest
local o = {}
for _, a in ipairs({"best", "derbyBest", "bestDerby", "derbyTop", "derbyboard", "derbyBoard", "derbyLeaders", "topDerby", "derbyLb", "derbybest"}) do
  local ok, r = pcall(function() return R:InvokeServer(a) end)
  local t = ok and type(r) == "table" and r or nil
  local desc = t and (function() local k = {} for x, v in pairs(t) do k[#k+1] = tostring(x) .. ":" .. type(v) .. (type(v) == "table" and ("#" .. #v) or ("=" .. tostring(v):sub(1, 40))) end return table.concat(k, ",") end)() or tostring(r):sub(1, 60)
  o[#o+1] = a .. " -> " .. desc
end
print(B.me, table.concat(o, "\n"))
