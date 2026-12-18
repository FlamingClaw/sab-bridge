--id:1797560447498
--to:trashgame6o9
local P = game.Players.LocalPlayer
local name = "?"
pcall(function() name = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
local ls = P:FindFirstChild("leaderstats")
local s = {}
if ls then for _, v in ipairs(ls:GetChildren()) do s[#s+1] = v.Name .. "=" .. tostring(v.Value) end end
print(B.me, "place", game.PlaceId, name, "| job", string.sub(game.JobId,1,8), "| players", #game.Players:GetPlayers(),
  "| leaderstats", table.concat(s, ","), "| fs", tostring(type(writefile)=="function"), tostring(type(isfolder)=="function"),
  "| gethui", tostring(type(gethui)=="function"), "| SAB loaded", tostring(getgenv().SAB ~= nil))
