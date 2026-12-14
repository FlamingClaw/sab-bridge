--id:1797241684603
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local dz = (d.gw or {}).derby or {}
local o = {}
for k, v in pairs(dz) do
  if type(v) == "table" then
    local n = 0 local ex = "" for kk, vv in pairs(v) do n = n + 1 if n == 1 then ex = tostring(kk) .. "=" .. (type(vv) == "table" and ("{" .. (function() local t = {} for a, b in pairs(vv) do t[#t+1] = tostring(a) .. ":" .. tostring(b) end return table.concat(t, ",") end)() .. "}") or tostring(vv)) end end
    o[#o+1] = k .. "[" .. n .. "] " .. ex:sub(1, 200)
  else o[#o+1] = k .. "=" .. tostring(v) end
end
print(B.me, table.concat(o, " | "))
