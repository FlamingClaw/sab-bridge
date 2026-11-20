--id:1795163814208
local B = ...
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
print("farm running", SAB and SAB.S.running, "ticked", SAB and #(SAB.CFG.targets or {}))
local RS = game.ReplicatedStorage
local LS = LP.PlayerScripts.LocalScript
for _, c in ipairs(LS:GetChildren()) do if c.Name:lower():find("tutor") then print("tutorial script", c:GetFullName()) local ok, s = pcall(decompile, c) if ok then B.post("tut_" .. c.Name, s) end for _, cc in ipairs(c:GetDescendants()) do local ok2, s2 = pcall(decompile, cc) if ok2 then B.post("tut_" .. c.Name .. "_" .. cc.Name, s2) end end end end
for _, m in ipairs(RS.Modules:GetChildren()) do
  local n = m.Name:lower()
  if n:find("tutor") or n:find("thanksgiving") or n:find("season") or n:find("quest") then
    print("module", m.Name)
    local ok, s = pcall(decompile, m) if ok then B.post("mod_" .. m.Name, s) end
    for _, cc in ipairs(m:GetDescendants()) do if cc:IsA("ModuleScript") then local ok2, s2 = pcall(decompile, cc) if ok2 then B.post("mod_" .. m.Name .. "_" .. cc.Name, s2) end end end
  end
end
local ok, st = pcall(function() return RS.Remotes.ThanksgivingAction:InvokeServer("state") end)
if ok then local keep = {} for k, v in pairs(st) do keep[k] = v end B.post("tg_state", B.ser(keep, 6)) print("state keys posted") end
