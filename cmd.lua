--id:1798205249508
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local o = {}
local function ser(v, d) if type(v) ~= "table" then return tostring(v) end if d > 4 then return "..." end local p = {} for k, x in pairs(v) do p[#p + 1] = tostring(k) .. "=" .. ser(x, d + 1) end table.sort(p) return "{" .. table.concat(p, ",") .. "}" end
local R = RS.Remotes.ClanRequest
local ok, s = pcall(function() return R:InvokeServer("state") end)
if ok and type(s) == "table" then
  local d = s.data or s
  o[#o + 1] = "WEEKLY " .. ser(d.weekly, 0)
  local ks = {} for k, v in pairs(d) do ks[#ks + 1] = k .. ":" .. type(v) end table.sort(ks) o[#o + 1] = "KEYS " .. table.concat(ks, " ")
  if d.clan then local c = {} for k, v in pairs(d.clan) do if type(v) ~= "table" then c[#c + 1] = k .. "=" .. tostring(v) end end table.sort(c) o[#o + 1] = "CLAN " .. table.concat(c, " ") o[#o + 1] = "MEM " .. ser(d.clan.members, 0):sub(1, 5000) end
end
task.wait(1.5)
local ok2, b = pcall(function() return R:InvokeServer("best") end)
local bs = ser(b, 0)
o[#o + 1] = "BEST len " .. #bs .. " " .. bs:sub(1, 9000)
B.post("week", table.concat(o, "\n")) print(B.me, "ok", #bs)
