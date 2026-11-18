--id:1794963919205
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes.PetRequest
local GP = require(game.ReplicatedStorage.Modules.GamepassPerks)
local function eq(i) for _ = 1, 8 do local ok, r = pcall(R.InvokeServer, R, "teamEquip", i) if ok and type(r) == "table" and r.ok then return true end task.wait(0.6) end end
local function hm(s) s = math.floor(s) return string.format("%dh%02dm", s // 3600, (s % 3600) // 60) end
local d = game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData"))
for i, tm in ipairs(d.teams) do
  eq(i) task.wait(0.8)
  local a = function(k) return tostring(LP:GetAttribute(k)) end
  print(("%-6s money x%s | extra rolls %s | glaze +%s rarer %s | wax speed %s long %s social %s | Apple Pie wax %s"):format(tm.name,
    a("PetIncomeMult"), a("PetExtraRolls"), a("PetGlazeBonus"), a("PetGlazeUp"), a("PetWaxSpeed"), a("PetLongWax"), a("PetSocialWax"),
    hm(GP.getWaxDuration(LP, "ApplePieButter"))))
  task.wait(1.2)
end
eq(1)
print("back on farm")
