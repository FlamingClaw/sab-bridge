--id:1794963887459
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes.PetRequest
local HS = game:GetService("HttpService")
local function data() return HS:JSONDecode(LP:GetAttribute("PetsData")) end
local function req(...) local ok, r = pcall(R.InvokeServer, R, ...) return ok and r or { ok = false, reason = tostring(r) } end
local function nameOf(d, id) for _, p in ipairs(d.pets) do if p.id == id then return (p.variant ~= "" and "Big " or "") .. p.name end end return "?" .. id end
local function same(a, b) if #a ~= #b then return false end local s = {} for _, x in ipairs(a) do s[x] = true end for _, x in ipairs(b) do if not s[x] then return false end end return true end
local function wear(ids)
  local want = {} for _, id in ipairs(ids) do want[id] = true end
  for _ = 1, 3 do
    local d = data()
    for _, id in ipairs(d.equipped) do if not want[id] then req("unequip", id) task.wait(0.3) end end
    d = data()
    local have = {} for _, id in ipairs(d.equipped) do have[id] = true end
    for _, id in ipairs(ids) do if not have[id] then local r = req("equip", id) if not r.ok then print("  equip", nameOf(d, id), r.reason) end task.wait(0.3) end end
    task.wait(0.4)
    if same(data().equipped, ids) then return true end
  end
  return false
end
local function make(name, ids)
  if not wear(ids) then print("could not wear the pets for", name) return end
  local r = req("teamNew")
  task.wait(0.5)
  if not (r.ok and r.index) then print("teamNew failed for", name, B.ser(r, 2)) return end
  local rr = req("teamRename", { index = r.index, name = name })
  task.wait(0.4)
  print("made", name, "at", r.index, "rename", rr.ok)
end
-- team 1 already holds the farm lineup: just name it
local d = data()
if same(d.teams[1].pets, { "73", "75", "52", "57", "116", "107" }) then
  local rr = req("teamRename", { index = 1, name = "farm" }) print("team 1 -> farm", rr.ok)
end
make("wax",   { "54", "37", "93", "112", "73", "75" })   -- Big Polar Bear, Snail, Big Goat, Elephant, 2 Big Capybara
make("glaze", { "94", "99", "45", "79", "73", "75" })    -- Unicorn, Big Jellyfish, 2 Rainbow Parrot, 2 Big Capybara
make("money", { "73", "75", "59", "52", "57", "107" })   -- 2 Big Capybara, Boba Axolotl, Kitsune, Eagle, Goldfish
task.wait(1.2)
local r = req("teamEquip", 1)
task.wait(0.6)
d = data()
for i, tm in ipairs(d.teams) do local n = {} for _, id in ipairs(tm.pets) do n[#n+1] = nameOf(d, id) end print(("team %d %-6s %s"):format(i, tm.name, table.concat(n, ", "))) end
local n = {} for _, id in ipairs(d.equipped) do n[#n+1] = nameOf(d, id) end
print("wearing:", table.concat(n, ", "), "| equip farm", r.ok)
local keys = {"PetIncomeMult","PetExtraRolls","PetGlazeBonus","PetGlazeUp","PetWaxSpeed","PetLongWax","PetSocialWax"}
local t = {} for _, k in ipairs(keys) do t[#t+1] = k .. "=" .. tostring(LP:GetAttribute(k)) end
print(table.concat(t, " "))
