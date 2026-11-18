--id:1794960853474
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
local keys = {"PetIncomeMult","PetPriceMult","PetOfflineMult","PetWaxSpeed","PetSocialWax","PetLongWax","PetGlazeBonus","PetGlazeUp","PetExtraRolls","PetCratePulls","PetWishCredits"}
local function snap(label)
  local t = {}
  for _, k in ipairs(keys) do t[#t+1] = k .. "=" .. tostring(LP:GetAttribute(k)) end
  local d = game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData"))
  print(label, "equipped=" .. table.concat(d.equipped, ","), table.concat(t, " "))
  return d
end
local d = snap("before")
local cur
for i, tm in ipairs(d.teams) do
  local same = #tm.pets == #d.equipped
  if same then local s = {} for _, id in ipairs(d.equipped) do s[id] = true end for _, id in ipairs(tm.pets) do if not s[id] then same = false end end end
  print("team", i, tm.name, table.concat(tm.pets, ","), same and "<- current" or "")
  if same then cur = i end
end
local glaze
for i, tm in ipairs(d.teams) do if tm.name:lower():find("glaze") then glaze = i end end
local t0 = os.clock()
local ok, r = pcall(function() return R.PetRequest:InvokeServer("teamEquip", glaze) end)
print("teamEquip glaze ->", ok, B.ser(r, 3), string.format("%.2fs", os.clock() - t0))
task.wait(0.5)
snap("glaze on")
t0 = os.clock()
ok, r = pcall(function() return R.PetRequest:InvokeServer("teamEquip", cur or 1) end)
print("teamEquip back ->", ok, B.ser(r, 3), string.format("%.2fs", os.clock() - t0))
task.wait(0.5)
snap("after")
