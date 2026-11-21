--id:1795254337046
local B = ...
local H = game.Players.LocalPlayer.PlayerScripts.LocalScript.AdminShowHandler
for _, c in ipairs(H:GetDescendants()) do
  if c:IsA("LuaSourceContainer") then local ok, s = pcall(decompile, c) if ok then B.post("as_" .. c.Name, s) end print(c.Name, ok and #s) end
end
local a = game.ReplicatedStorage.Assets:FindFirstChild("AdminShow")
if a then local t = {} for _, c in ipairs(a:GetDescendants()) do t[#t + 1] = c:GetFullName() .. " (" .. c.ClassName .. ")" end B.post("as_assets", table.concat(t, "\n")) print("assets", #t) end
