--id:1795640249304
local B = ...
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local out = {}
local function p(...) local t = {} for i = 1, select("#", ...) do t[#t+1] = tostring((select(i, ...))) end out[#out+1] = table.concat(t, " ") end

-- 1. module list
local mods = RS:FindFirstChild("Modules")
local names = {}
if mods then for _, m in ipairs(mods:GetDescendants()) do if m:IsA("ModuleScript") then names[#names+1] = m:GetFullName():gsub("^ReplicatedStorage%.Modules%.", "") end end end
table.sort(names)
p("== modules (" .. #names .. ")") p(table.concat(names, ", "))

-- 2. remotes
local rem = {}
for _, d in ipairs(RS:GetDescendants()) do if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then rem[#rem+1] = d.ClassName:sub(1,6) .. " " .. d:GetFullName() end end
table.sort(rem)
p("== remotes (" .. #rem .. ")") for _, r in ipairs(rem) do p(r) end

-- 3. newest update log entry
pcall(function()
  local ul = require(mods:FindFirstChild("UpdateLog", true))
  p("== update log [1] and [2]")
  p(B.ser(ul[1], 4)) p(B.ser(ul[2], 4))
end)

-- 4. player attributes with pass/season/battle/trade/tier keywords
p("== interesting attributes")
local a = LP:GetAttributes()
local ks = {} for k in pairs(a) do ks[#ks+1] = k end table.sort(ks)
for _, k in ipairs(ks) do
  local kl = k:lower()
  if kl:find("pass") or kl:find("season") or kl:find("battle") or kl:find("trade") or kl:find("tier") or kl:find("rank") or kl:find("xp") or kl:find("point") or kl:find("event") or kl:find("quest") or kl:find("best") then p("  " .. k .. "=" .. tostring(a[k])) end
end
B.post("scan1", table.concat(out, "\n"))
print("posted", #out, "lines")
