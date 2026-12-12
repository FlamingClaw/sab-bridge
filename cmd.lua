--id:1797111565698
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local hits = {}
for _, m in ipairs(RS.Modules:GetChildren()) do
  if m:IsA("ModuleScript") and (m.Name:find("Rarit") or m.Name:find("Roll") or m.Name:find("Luck") or m.Name:find("Odds")) then
    local ok, v = pcall(require, m)
    local ok2, s = pcall(HS.JSONEncode, HS, v)
    hits[#hits+1] = m.Name .. ": " .. (ok2 and s or tostring(v)):sub(1, 1500)
  end
end
print(B.me, "\n" .. table.concat(hits, "\n"))
