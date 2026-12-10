--id:1796944586010
--to:autofarmcash0,GrayHairedFairy
local p = getgenv().SAB.S.plot
local out = {}
for _, st in ipairs(p.WaxStations:GetChildren()) do
  local at = {} for k, v in pairs(st:GetAttributes()) do at[#at+1] = k .. "=" .. tostring(v):sub(1, 20) end
  local pr = {} for _, d in ipairs(st:GetDescendants()) do if d:IsA("ProximityPrompt") then pr[#pr+1] = d.Name .. (d.Enabled and "+" or "-") .. d.ActionText end end
  out[#out+1] = st.Name .. "{" .. table.concat(at, ",") .. "}[" .. table.concat(pr, ",") .. "]"
end
table.sort(out, function(a, b) return (tonumber(a:match("^%d+")) or 0) < (tonumber(b:match("^%d+")) or 0) end)
print(B.me, "WaxStations attr", game.Players.LocalPlayer:GetAttribute("WaxStations"), "|", table.concat(out, " ; "):sub(1, 2500))
