--id:1794961959901
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
local keys = {"IncomePerSecond","SteadyIncomePerSecond","MoneyMult","MoneyMultLevel","VIP","PetIncomeMult","FriendBoost","DailyBoostMult","DailyBoostEndsAt","GuildUpMoney","GuildPerkIncome","LuckPercent","LuckRange","OfflineBoosts","GuildPetGifts","CurrentWeather","WaxBoostEnds","FastWax","SuperFastWax","GuildPerkWax","GuildUpWax","GuildPerkGlaze","GuildUpGlaze","GuildUpLuck","GuildPerkLuck","ServerLuck","PetSocialWax","PetWaxSpeed","PetLongWax"}
local function st()
  local ok, v = pcall(function() return R.EditStack:InvokeServer("State", nil) end)
  local e = v.state.entries
  local plain, gold
  for _, x in ipairs(e) do if x.glaze == "" then plain = plain or x.perSecond else gold = gold or x.perSecond end end
  return v.state.incomePerSecond, plain, gold
end
local function snap(label)
  local inc, plain, gold = st()
  print(label, "stack income", inc, "plain/base", plain / 312500000000000, "golden/base", gold and gold / 312500000000000, "attr IPS", LP:GetAttribute("IncomePerSecond"))
end
local a = {}
for _, k in ipairs(keys) do a[#a+1] = k .. "=" .. tostring(LP:GetAttribute(k)) end
print(table.concat(a, "\n"))
print("server now", workspace:GetServerTimeNow())
-- weather: find where it lives
for _, inst in ipairs({workspace, game.ReplicatedStorage, game.Lighting}) do
  for k, v in pairs(inst:GetAttributes()) do print("attr", inst.Name, k, tostring(v):sub(1,120)) end
end
snap("money team")
local function eq(i) for _ = 1, 8 do local ok, r = pcall(function() return R.PetRequest:InvokeServer("teamEquip", i) end) if ok and type(r)=="table" and r.ok then return true end task.wait(0.6) end end
eq(3) task.wait(3)
snap("time team (no money pets)") print("PetIncomeMult now", LP:GetAttribute("PetIncomeMult"))
eq(1) task.wait(3)
snap("money team again") print("PetIncomeMult now", LP:GetAttribute("PetIncomeMult"))
