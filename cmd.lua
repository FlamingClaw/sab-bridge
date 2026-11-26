--id:1795720391718
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local FU, PX = SAB.FU, SAB.PX
local HS = game:GetService("HttpService")
local function pets(pl) local ok, d = pcall(function() return HS:JSONDecode(pl:GetAttribute("PetsData")) end) return ok and d end
local md = PX.data()
local minv = T.inventory(md)
-- the main's spare pool, as pet entries
local pool = {}
for _, p in ipairs(md.pets) do
  local e = minv[p.name]
  for _, v in ipairs({ "", "Big", "Huge" }) do
    for _, id in ipairs(e.spare[v]) do if id == tostring(p.id) then pool[#pool + 1] = { id = "M" .. p.id, name = p.name, variant = p.variant or "" } end end
  end
end
print("main spare pool", #pool)
for _, s in ipairs(T.peers()) do
  if s.role == "alt" and s.player then
    local d = pets(s.player)
    local own = {}
    for _, p in ipairs(d.pets or {}) do own[#own + 1] = { id = tostring(p.id), name = p.name, variant = p.variant or "" } end
    local all = {} for _, x in ipairs(own) do all[#all + 1] = x end for _, x in ipairs(pool) do all[#all + 1] = x end
    local out = {}
    for _, role in ipairs({ "farm", "full", "glaze", "wax" }) do
      local ids0, s0 = FU.best(role, own, 3)
      local ids1, s1 = FU.best(role, all, 3)
      local nm = {}
      for _, id in ipairs(ids1) do for _, x in ipairs(all) do if x.id == id then nm[#nm + 1] = (id:sub(1,1) == "M" and "*" or "") .. PX.nice(x.name, x.variant) end end end
      out[#out + 1] = ("%s %.3f->%.3f [%s]"):format(role, s0, s1, table.concat(nm, ", "))
    end
    print(s.name, table.concat(out, " | "))
  end
end
