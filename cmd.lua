--id:1794964075091
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes.PetRequest
local HS = game:GetService("HttpService")
local function data() return HS:JSONDecode(LP:GetAttribute("PetsData")) end
local function req(...) local ok, r = pcall(R.InvokeServer, R, ...) return ok and r or { ok = false, reason = tostring(r) } end
local function nameOf(d, id) for _, p in ipairs(d.pets) do if p.id == id then return (p.variant ~= "" and "Big " or "") .. p.name end end return "?" .. id end
local function same(a, b) if #a ~= #b then return false end local s = {} for _, x in ipairs(a) do s[x] = true end for _, x in ipairs(b) do if not s[x] then return false end end return true end
local ids = { "73", "75", "59", "88", "52", "107" } -- 2 Big Capybara, Boba Axolotl, Big Seal, Kitsune, Goldfish
local want = {} for _, id in ipairs(ids) do want[id] = true end
for _ = 1, 3 do
  local d = data()
  for _, id in ipairs(d.equipped) do if not want[id] then req("unequip", id) task.wait(0.3) end end
  d = data() local have = {} for _, id in ipairs(d.equipped) do have[id] = true end
  for _, id in ipairs(ids) do if not have[id] then req("equip", id) task.wait(0.3) end end
  task.wait(0.4)
  if same(data().equipped, ids) then break end
end
local r = req("teamNew") task.wait(0.5)
local rr = req("teamRename", { index = r.index, name = "full" }) task.wait(2.5)
print("full team made:", r.ok, r.index, rr.ok, "| money x" .. tostring(LP:GetAttribute("PetIncomeMult")), "extra rolls", LP:GetAttribute("PetExtraRolls"))
task.wait(1)
req("teamEquip", 1) task.wait(0.5)
local d = data()
for i, tm in ipairs(d.teams) do local n = {} for _, id in ipairs(tm.pets) do n[#n+1] = nameOf(d, id) end print(("team %d %-6s %s"):format(i, tm.name, table.concat(n, ", "))) end
print("farm loaded:", getgenv().SAB ~= nil)
