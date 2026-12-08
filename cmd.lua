--id:1796708583389
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function dump(t, p, dep) for k, v in pairs(t) do if type(v) == "table" then if dep < 3 then dump(v, p .. tostring(k) .. ".", dep + 1) end elseif type(v) ~= "function" then out[#out + 1] = p .. tostring(k) .. "=" .. tostring(v):sub(1, 50) end end end
for _, m in ipairs(RS.Modules:GetChildren()) do
  if m:IsA("ModuleScript") then
    local ok, t = pcall(require, m)
    if ok and type(t) == "table" then
      local tmp = {} local save = out out = tmp dump(t, "", 0) out = save
      for _, l in ipairs(tmp) do local ll = l:lower() if ll:find("gift") or ll:find("give") then out[#out + 1] = m.Name .. ": " .. l end end
    end
  end
end
local PS = game.Players.LocalPlayer.PlayerScripts
local names = {} for _, d in ipairs(PS:GetDescendants()) do if d.Name:lower():find("gift") or d.Name:lower():find("give") then names[#names+1] = d:GetFullName() end end
for _, d in ipairs(RS.Remotes:GetChildren()) do if d.Name:lower():find("gift") or d.Name:lower():find("give") then names[#names+1] = d.Name end end
print(B.me, table.concat(names, ", "), "||", table.concat(out, " ; "):sub(1, 5000))
