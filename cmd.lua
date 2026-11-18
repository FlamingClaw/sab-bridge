--id:1794963804180
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes.PetRequest
local HS = game:GetService("HttpService")
local function data() return HS:JSONDecode(LP:GetAttribute("PetsData")) end
local function req(...) local ok, r = pcall(R.InvokeServer, R, ...) return ok and r or { ok = false, reason = tostring(r) } end
local function nameOf(d, id) for _, p in ipairs(d.pets) do if p.id == id then return (p.variant ~= "" and "Big " or "") .. p.name end end return "?" .. id end
local function wear(ids)
  local want = {} for _, id in ipairs(ids) do want[id] = true end
  for _ = 1, 3 do
    local d = data()
    for _, id in ipairs(d.equipped) do if not want[id] then local r = req("unequip", id) if not r.ok then print("  unequip", nameOf(d, id), r.reason) end task.wait(0.3) end end
    d = data()
    local have = {} for _, id in ipairs(d.equipped) do have[id] = true end
    for _, id in ipairs(ids) do if not have[id] then local r = req("equip", id) if not r.ok then print("  equip", nameOf(d, id), r.reason) end task.wait(0.3) end end
    task.wait(0.5)
    d = data()
    local ok = #d.equipped == #ids
    for _, id in ipairs(d.equipped) do if not want[id] then ok = false end end
    if ok then return true end
  end
  return false
end
local plan = {
  { index = 2, name = "farm",  ids = { "73", "75", "52", "57", "116", "107" } }, -- 2 Big Capybara, Kitsune, 2 Eagle, Goldfish
  { index = 3, name = "time",  ids = { "54", "37", "93", "112", "73", "75" } },  -- Big Polar Bear, Snail, Big Goat, Elephant, 2 Big Capybara
  { index = 4, name = "glaze", ids = { "94", "99", "45", "79", "73", "75" } },   -- Unicorn, Big Jellyfish, 2 Rainbow Parrot, 2 Big Capybara
}
for _, t in ipairs(plan) do
  local worn = wear(t.ids)
  local r = req("teamSave", t.index)
  local d = data()
  if d.teams[t.index].name ~= t.name then local rr = req("teamRename", { index = t.index, name = t.name }) if not rr.ok then print("  rename failed", rr.reason) end end
  task.wait(0.5)
  d = data()
  local names = {} for _, id in ipairs(d.teams[t.index].pets) do names[#names + 1] = nameOf(d, id) end
  print(("team %d '%s': worn=%s saved=%s -> %s"):format(t.index, d.teams[t.index].name, tostring(worn), tostring(r.ok), table.concat(names, ", ")))
end
task.wait(1.2)
local r = req("teamEquip", 2)
task.wait(0.5)
local d = data()
local names = {} for _, id in ipairs(d.equipped) do names[#names + 1] = nameOf(d, id) end
print("now wearing:", table.concat(names, ", "), "| equip farm:", r.ok, r.reason)
for i, tm in ipairs(d.teams) do print("team", i, tm.name, #tm.pets .. " pets") end
local keys = {"PetIncomeMult","PetExtraRolls","PetGlazeBonus","PetGlazeUp","PetWaxSpeed","PetLongWax","PetSocialWax"}
local t = {} for _, k in ipairs(keys) do t[#t+1] = k .. "=" .. tostring(LP:GetAttribute(k)) end
print(table.concat(t, " "))
