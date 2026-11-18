--id:1794960870282
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
local t0 = os.clock()
for i = 1, 40 do
  local ok, r = pcall(function() return R.PetRequest:InvokeServer("teamEquip", 1) end)
  print(string.format("%.1fs", os.clock() - t0), ok, B.ser(r, 2))
  if ok and type(r) == "table" and r.ok then break end
  task.wait(1)
end
task.wait(0.5)
local d = game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData"))
print("equipped", table.concat(d.equipped, ","), "income", LP:GetAttribute("PetIncomeMult"), "social", LP:GetAttribute("PetSocialWax"), "glaze", LP:GetAttribute("PetGlazeBonus"))
