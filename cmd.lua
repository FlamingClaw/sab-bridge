--id:1794964800993
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes.PetRequest
local HS = game:GetService("HttpService")
local function data() return HS:JSONDecode(LP:GetAttribute("PetsData")) end
local function req(...) local ok, r = pcall(R.InvokeServer, R, ...) return ok and r or { ok = false, reason = tostring(r) } end
local function nameOf(d, id) for _, p in ipairs(d.pets) do if p.id == id then return (p.variant ~= "" and "Big " or "") .. p.name end end return "?" .. id end
local function same(a, b) if #a ~= #b then return false end local s = {} for _, x in ipairs(a) do s[x] = true end for _, x in ipairs(b) do if not s[x] then return false end end return true end
-- 1. newest build
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 114499 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 114499 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(6)
local SAB = getgenv().SAB
local C = SAB.CFG
C.Teams = false -- 2. pause while editing
task.wait(1)
-- 3. sell the spares (never one that is worn or in a team)
local d = data()
local used = {} for _, t in ipairs(d.teams) do for _, id in ipairs(t.pets) do used[id] = true end end
for _, id in ipairs(d.equipped) do used[id] = true end
local sell = { ["48"] = "MoonRabbit", ["84"] = "Parrot", ["92"] = "Parrot", ["117"] = "Parrot" }
for id, nm in pairs(sell) do
  local p for _, x in ipairs(d.pets) do if x.id == id then p = x end end
  if p and p.name == nm and p.variant == "" and not used[id] then
    local r = req("sell", id) print("sold", nm, id, r.ok, r.text or r.reason or "") task.wait(0.4)
  else print("skipped", nm, id, p and "in use" or "already gone") end
end
-- 4. Big Pony in for the Kitsune
local plan = { [1] = { "73", "75", "19", "57", "116", "107" }, [4] = { "73", "75", "59", "19", "57", "107" }, [5] = { "73", "75", "59", "88", "19", "107" } }
for idx, ids in pairs(plan) do
  local want = {} for _, id in ipairs(ids) do want[id] = true end
  for _ = 1, 3 do
    local dd = data()
    for _, id in ipairs(dd.equipped) do if not want[id] then req("unequip", id) task.wait(0.3) end end
    dd = data() local have = {} for _, id in ipairs(dd.equipped) do have[id] = true end
    for _, id in ipairs(ids) do if not have[id] then req("equip", id) task.wait(0.3) end end
    task.wait(0.4)
    if same(data().equipped, ids) then break end
  end
  local r = req("teamSave", idx) task.wait(0.5)
  local dd = data()
  local n = {} for _, id in ipairs(dd.teams[idx].pets) do n[#n+1] = nameOf(dd, id) end
  print(("team %d %s saved=%s ok=%s: %s"):format(idx, dd.teams[idx].name, tostring(r.ok), tostring(same(dd.teams[idx].pets, ids)), table.concat(n, ", ")))
end
-- 5. the automation
C.Pets = {
  Kitsune = { b = true, w = true }, Unicorn = { b = true, w = true }, Goldfish = { b = true, w = true },
  Snail = { b = true, w = true }, Elephant = { b = true, w = true }, Triceratops = { b = true, w = true },
  Kangaroo = { b = true }, Goat = { b = true }, BobaAxolotl = { b = true },
}
C.PetBuy, C.PetWish = true, true
C.Teams, C.TeamNormal, C.TeamFull, C.TeamGlaze, C.TeamWax, C.GlazeLead = true, "farm", "full", "glaze", "wax", 45
SAB.PF.lite(true)
C.MemLimit = 2000
pcall(SAB.PX.paintAll) pcall(SAB.TM.paint) pcall(SAB.PF.paint)
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
SAB.U.cfgName.Text = "apple pie"
tap(SAB.U.cfgSave)
task.wait(1)
local raw = readfile("SAB/configs/apple pie.txt")
print("config saved:", #raw, "bytes | autoload:", readfile("SAB/autoload.txt"), "| autoexec v2:", readfile("autoexec/SAB_autoload.lua"):find("SAB autoloader v2", 1, true) ~= nil)
for _, k in ipairs({ "B|PetBuy|1", "B|PetWish|1", "B|Teams|1", "B|Lite|1", "B|AutoStart|1", "B|AutoRoll|1", "B|Rejoin|1", "S|TeamNormal|farm", "S|TeamFull|full", "P|Kitsune|bw", "P|Kangaroo|b" }) do
  if not raw:find(k, 1, true) then print("  MISSING in config:", k) end
end
task.wait(8)
print("adopt:", SAB.PX.buyMsg) print("wish:", SAB.PX.wishMsg) print("teams:", SAB.TM.msg)
print("owned now:", #data().pets)
print(SAB.U.log.Text)
