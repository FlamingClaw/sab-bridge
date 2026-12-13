--id:1797121430092
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local o = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" then
      for a, b in src:gmatch('request%(%s*"(call%w*)"%s*,?([^%)]*)%)') do o[#o+1] = s.Name .. ": " .. a .. " (" .. b:sub(1, 60) .. ")" end
    end
  end
end
local RS = game:GetService("ReplicatedStorage")
local cfgs = {}
for _, m in ipairs(RS.Modules:GetChildren()) do if m.Name:find("Guild") or m.Name:find("Clan") then local okm, v = pcall(require, m) if okm and type(v) == "table" and (v.calls or v.Calls or v.callCooldown or v.CALLS) then cfgs[#cfgs+1] = m.Name .. ": " .. game:GetService("HttpService"):JSONEncode(v.calls or v.Calls or {}):sub(1, 800) .. " cd " .. tostring(v.callCooldown) end end end
print(B.me, "\n" .. table.concat(o, "\n"), "\n" .. table.concat(cfgs, "\n"))
