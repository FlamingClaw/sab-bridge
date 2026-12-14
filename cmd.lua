--id:1797279710577
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local dz = d.gw.derby
local names = {} for _, p in ipairs(game.Players:GetPlayers()) do names[p.UserId] = p.Name end
local o = {}
for _, p in ipairs(dz.points) do
  if names[p.u] then
    local k = {} for a, b in pairs(p.k or {}) do k[#k+1] = a .. "=" .. b end table.sort(k)
    o[#o+1] = names[p.u] .. " " .. p.d .. " [" .. table.concat(k, " ") .. "]"
  end
end
local mk = {} for a, b in pairs(dz.mineK or {}) do mk[#mk+1] = a .. "=" .. b end
print(B.me, "mineK", table.concat(mk, " "), "\n" .. table.concat(o, "\n"))
