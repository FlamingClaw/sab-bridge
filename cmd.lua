--id:1798203276098
--to:all
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local o = {}
local function ser(v, d)
  if type(v) ~= "table" then return tostring(v) end
  if d > 6 then return "..." end
  local p = {} for k, x in pairs(v) do p[#p + 1] = tostring(k) .. "=" .. ser(x, d + 1) end table.sort(p)
  return "{" .. table.concat(p, ",") .. "}"
end
local ok, r = pcall(function() return RS.Remotes.GetStats:InvokeServer() end)
if type(r) == "table" then for i, g in ipairs(r) do o[#o + 1] = ser(g, 1) end if #r == 0 then o[#o+1] = ser(r, 1) end else o[#o + 1] = tostring(ok) .. " " .. tostring(r) end
local ok2, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
if ok2 and type(v) == "table" and type(v.state) == "table" then
  local s = v.state local ks = {} for k, x in pairs(s) do if type(x) ~= "table" then ks[#ks + 1] = k .. "=" .. tostring(x) else ks[#ks + 1] = k .. "#" .. #x end end o[#o + 1] = "EDIT " .. table.concat(ks, " ")
  local c = {} for _, e in ipairs(s.stored or s.inventory or {}) do local k = tostring(e.name) .. "/" .. tostring(e.glaze or "") c[k] = (c[k] or 0) + (tonumber(e.count) or 1) end
  local l = {} for k, n in pairs(c) do l[#l + 1] = k .. "x" .. n end table.sort(l) o[#o + 1] = "STORED " .. table.concat(l, ";")
end
o[#o + 1] = "inc " .. tostring(LP:GetAttribute("IncomePerSecond")) .. " t " .. workspace:GetServerTimeNow()
local O = getgenv().INC_OBS
if O then for _, e in ipairs(O.place) do o[#o + 1] = ("PLACE %s %d prev %s gb %s left %d | %s"):format(tostring(e.name), e.at - O.t0, tostring(e.prev), tostring(e.gb), e.ends - e.at, tostring(e.snap)) end end
B.post("gs", table.concat(o, "\n")) print(B.me, "ok", #o)
