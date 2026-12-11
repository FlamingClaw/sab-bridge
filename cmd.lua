--id:1796958258996
--to:autofarmcash0
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local P = SAB.S.plot
local out = {}
for _, w in ipairs(P.WaxStations:GetChildren()) do
  if not w:GetAttribute("HasSquishy") then
    local a = {} for k, v in pairs(w:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(v) end
    local pr = {} for _, d in ipairs(w:GetDescendants()) do if d:IsA("ProximityPrompt") then pr[#pr+1] = d.Name .. "(" .. tostring(d.Enabled) .. "," .. d.ActionText .. "," .. d.ObjectText .. ")" end end
    local pp = w:FindFirstChildWhichIsA("BasePart", true)
    local hrp = LP.Character.HumanoidRootPart
    out[#out+1] = w.Name .. " attrs[" .. table.concat(a, ",") .. "] prompts[" .. table.concat(pr, ";") .. "] dist " .. (pp and math.floor((pp.Position - hrp.Position).Magnitude) or -1)
  end
end
print(B.me, "WaxStations attr", LP:GetAttribute("WaxStations"), "kids", #P.WaxStations:GetChildren(), "\n" .. table.concat(out, "\n"))
