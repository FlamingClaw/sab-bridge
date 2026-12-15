--id:1797299553101
--to:o_oFlame3
local R = game.ReplicatedStorage.Remotes.ClanRequest
local function d(t, depth) if type(t) ~= "table" then return tostring(t) end if depth > 2 then return "{..}" end local o, n = {}, 0 for k, v in pairs(t) do n = n + 1 if n > 6 then o[#o+1] = "..+" break end o[#o+1] = tostring(k) .. "=" .. d(v, depth + 1) end return "{" .. table.concat(o, ",") .. "}" end
for _, a in ipairs({ {"best"}, {"best", "derby"}, {"derby"}, {"best", "Derby"} }) do
  local ok, r = pcall(function() return R:InvokeServer(table.unpack(a)) end)
  print(B.me, table.concat(a, ","), "->", d(r, 0):sub(1, 700))
end
