--id:1797299494269
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local function keys(t) local k = {} for a, v in pairs(t or {}) do k[#k+1] = tostring(a) .. ":" .. type(v) .. (type(v) == "table" and ("#" .. #v) or "") end return table.concat(k, " ") end
print(B.me, "TOP:", keys(d), "\nGW:", keys(d.gw), "\nDERBY:", keys(d.gw and d.gw.derby))
local o = {} for _, m in ipairs(RS.Modules:GetChildren()) do if m.Name:lower():find("derby") or m.Name:lower():find("leader") then o[#o+1] = m.Name end end
local r = {} for _, m in ipairs(RS.Remotes:GetChildren()) do if m.Name:lower():find("leader") or m.Name:lower():find("derby") or m.Name:lower():find("lb") then r[#r+1] = m.Name end end
print(B.me, "mods", table.concat(o, ","), "remotes", table.concat(r, ","))
