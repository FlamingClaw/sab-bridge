--id:1795289858332
local B = ...
local M = game.ReplicatedStorage.Modules
for _, n in ipairs({ "StackSlots", "UpdateLog", "DailyRewards", "DailyButterPick", "FinishWaxTiers", "BaseDecor", "PantryShapes", "GuildExtras", "StackIncome", "PlotInfo", "WaxPrices", "Unseat", "ShopProducts" }) do
  local m = M:FindFirstChild(n)
  if m then
    local ok, d = pcall(require, m) if ok then B.post("d_" .. n, B.ser(d, 6, 80)) end
    local ok2, s = pcall(decompile, m) if ok2 then B.post("s_" .. n, s) end
  end
end
local LP = game.Players.LocalPlayer
local a = {} for k, v in pairs(LP:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end table.sort(a) B.post("plrattrs", table.concat(a, "\n"))
local ls = {} for _, v in ipairs(LP:GetChildren()) do ls[#ls + 1] = v.Name .. ":" .. v.ClassName end print("player kids", table.concat(ls, " "))
local ldr = LP:FindFirstChild("leaderstats") if ldr then for _, v in ipairs(ldr:GetChildren()) do print("  ls", v.Name, v.Value) end end
local ok, s = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
if ok then print("stack", #s.state.entries, "/", s.state.capacity) end
print("done")
