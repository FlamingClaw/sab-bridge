--id:1796928110058
--to:o_oFlame3
local SAB = getgenv().SAB
local cs = SAB.S.plot:FindFirstChild("CrateStand")
local out = {}
for _, d in ipairs(cs:GetDescendants()) do
  if d:IsA("ProximityPrompt") then out[#out+1] = "PROMPT " .. d:GetFullName():sub(-60) .. " en=" .. tostring(d.Enabled) .. " act=" .. d.ActionText .. " obj=" .. d.ObjectText .. " dist=" .. d.MaxActivationDistance end
end
local h = cs.Holder
for _, m in ipairs(h:GetChildren()) do
  local at = {} for k, v in pairs(m:GetAttributes()) do at[#at+1] = k .. "=" .. tostring(v) end
  out[#out+1] = "HOLDER " .. m.Name .. " {" .. table.concat(at, " | ") .. "} kids=" .. #m:GetChildren()
  for _, c in ipairs(m:GetChildren()) do if not c:IsA("BasePart") then out[#out+1] = "  child " .. c.ClassName .. ":" .. c.Name end end
end
-- anything butter-looking near the stand
for _, d in ipairs(cs:GetDescendants()) do if d:IsA("Model") and d.Name:find("Butter") then out[#out+1] = "BUTTER " .. d:GetFullName():sub(-80) end end
print(B.me, table.concat(out, " ; "):sub(1, 3000))
