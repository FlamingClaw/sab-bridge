--id:1795254268717
local B = ...
local LP = game.Players.LocalPlayer
local RS = game.ReplicatedStorage
local LS = LP.PlayerScripts.LocalScript
local names = {}
for _, c in ipairs(LS:GetDescendants()) do
  local n = c.Name
  if n:find("Admin") or n:find("Index") or n:find("Discovery") or n:find("Luck") or n:find("Event") or n:find("Boost") then
    names[#names + 1] = c:GetFullName()
    if c:IsA("LuaSourceContainer") then local ok, s = pcall(decompile, c) if ok then B.post("adm_" .. n, s) end end
  end
end
for _, n in ipairs({ "IndexRowInfo", "AdminShowConfig", "GlazeOdds", "StackIncome", "UpdateLog", "ServerLuckConfig", "WeatherConfig", "SquishyRNG" }) do
  local m = RS.Modules:FindFirstChild(n)
  if m then local ok, s = pcall(decompile, m) if ok then B.post("mod2_" .. n, s) end
    local ok2, d = pcall(require, m) if ok2 then B.post("data2_" .. n, B.ser(d, 7)) end end
end
local ok, s = pcall(function() return RS.Remotes.AdminShowSync:InvokeServer() end)
B.post("adminsync", tostring(ok) .. "\n" .. (ok and B.ser(s, 6) or tostring(s)))
print(table.concat(names, "\n"))
print("sync", ok, type(s))
