--id:1795359795125
local SAB = getgenv().SAB
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
local LP = game.Players.LocalPlayer
print("fuseNeed(me, Big)", pcall(PI.fuseNeed, LP, "Big"), "| fuseNeed(me, Huge)", pcall(PI.fuseNeed, LP, "Huge"), "| (me, '')", pcall(PI.fuseNeed, LP, ""))
print("socialLuck desc:", PI.Pets.Goldfish.description, "| socialWax:", PI.Pets.Elephant.description, "| income:", PI.Pets.Capybara.description)
local d = SAB.PX.data()
local byId = {} for _, p in ipairs(d.pets) do byId[tostring(p.id)] = p end
local roles = { farm = "farm", wax = "wax", glaze = "glaze", money = "full", full = "full" }
for _, t in ipairs(d.teams) do
  local role = roles[t.name]
  if role then
    local list = {}
    for _, id in ipairs(t.pets) do local p = byId[tostring(id)] if p then list[#list + 1] = { id = p.id, name = p.name, variant = p.variant or "" } end end
    local base = SAB.FU.score(role, list)
    local out = {}
    for i, p in ipairs(list) do
      local alt = {} for j, q in ipairs(list) do alt[j] = { id = q.id, name = q.name, variant = q.variant } end
      alt[i].variant = "Huge"
      local s = SAB.FU.score(role, alt)
      out[#out + 1] = ("%s%s %+.3f"):format(p.variant ~= "" and p.variant .. " " or "", p.name, s - base)
    end
    print(("team %s (%s) score %.3f | Huge swap gains: %s"):format(t.name, role, base, table.concat(out, ", ")))
  end
end
