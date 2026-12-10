--id:1796928060984
--to:o_oFlame3
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local cs = SAB.S.plot:FindFirstChild("CrateStand")
local out = {}
for _, d in ipairs(cs:GetDescendants()) do
  local s = d.ClassName .. ":" .. d.Name
  if d:IsA("ProximityPrompt") then s = s .. "(en=" .. tostring(d.Enabled) .. " " .. d.ActionText .. ")" end
  local at = {} for k, v in pairs(d:GetAttributes()) do at[#at+1] = k .. "=" .. tostring(v):sub(1, 30) end
  if #at > 0 then s = s .. "{" .. table.concat(at, ",") .. "}" end
  out[#out+1] = s
end
local at = {} for k, v in pairs(cs:GetAttributes()) do at[#at+1] = k .. "=" .. tostring(v) end
print(B.me, "paused:", tostring(LP:GetAttribute("AutoRollPaused")), "| stand attrs", table.concat(at, ","), "| ", table.concat(out, " ; "):sub(1, 2500))
