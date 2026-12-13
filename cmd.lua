--id:1797134728292
--to:GrayHairedFairy
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local o = {}
for _, m in ipairs(RS.Modules:GetChildren()) do
  local l = m.Name:lower()
  if l:find("camp") or l:find("night") or l:find("fire") then local ok, v = pcall(require, m) o[#o+1] = m.Name .. ": " .. (ok and (pcall(HS.JSONEncode, HS, v) and HS:JSONEncode(v) or tostring(v)) or "ERR"):sub(1, 900) end
end
local I = workspace:FindFirstChild("Islands")
local f = {} for _, c in ipairs(I and I:GetChildren() or {}) do local k = {} for _, d in ipairs(c:GetChildren()) do if d.Name:find("Night") or d.Name:find("Camp") or d.Name:find("Fire") then k[#k+1] = d.Name .. "(" .. #d:GetChildren() .. ")" end end f[#f+1] = c.Name .. ":" .. table.concat(k, ",") end
local r = {} for _, d in ipairs(workspace:GetChildren()) do if d.Name:find("Night") or d.Name:find("Camp") then r[#r+1] = d.Name .. "(" .. #d:GetChildren() .. ")" end end
print(B.me, "\n" .. table.concat(o, "\n"), "\nIslands:", table.concat(f, " | "), "\nroot:", table.concat(r, ","))
