--id:1796945686515
--to:FlamedYou2
local out = {}
for _, p in ipairs(workspace.Plots:GetChildren()) do
  local at = {} for k, v in pairs(p:GetAttributes()) do at[#at+1] = k .. "=" .. tostring(v):sub(1, 20) end
  local pv = p:IsA("Model") and p:GetPivot().Position or nil
  out[#out+1] = p.Name .. "{" .. table.concat(at, ",") .. "} @" .. tostring(pv and math.floor(pv.X) .. "," .. math.floor(pv.Z))
end
local g = game.Players:FindFirstChild("GrayHairedFairy")
print(B.me, "streaming", tostring(workspace.StreamingEnabled), "| gray char", tostring(g and g.Character), tostring(g and g.Character and g.Character:FindFirstChild("HumanoidRootPart")), "| ", table.concat(out, " ; "):sub(1, 2500))
