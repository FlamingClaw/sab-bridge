--id:1794965781299
local B = ...
local SAB = getgenv().SAB
local C = SAB.CFG
C.Pets = {
  Kitsune = { b = true, w = true, f = 1 },      -- 3 more -> Big Kitsune (luck 3 = cap on its own)
  Unicorn = { b = true, w = true, f = 3 },      -- 3 Big Unicorns + Big Jellyfish = glaze cap
  Goldfish = { b = true, w = true, f = 1 },     -- Big Goldfish: social luck 3
  Snail = { b = true, w = true, f = 1 },        -- Big Snail: long wax 0.3 = cap
  Elephant = { b = true, w = true, f = 1 },     -- Big Elephant: social wax 0.3
  Triceratops = { b = true, w = true, f = 1 },  -- Big Triceratops: 30% of waxes start half done
  Kangaroo = { b = true, w = true, f = 2 },     -- 2 Big Kangaroos: cash gift cap (+15% money)
  Goat = { b = true, w = true, f = 2 },         -- a 2nd Big Goat: head start cap
  BobaAxolotl = { b = true, w = true, f = 1 },  -- Big Boba: +15% money (social)
}
C.PetBuy, C.PetWish, C.AutoFuse, C.AutoBuild, C.Teams = true, true, true, true, true
pcall(SAB.PX.paintAll) pcall(SAB.TM.paint)
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
SAB.U.cfgName.Text = "apple pie"
tap(SAB.U.cfgSave)
task.wait(1)
local raw = readfile("SAB/configs/apple pie.txt")
for _, k in ipairs({ "B|AutoFuse|1", "B|AutoBuild|1", "B|PetBuy|1", "B|PetWish|1", "B|Teams|1", "B|Lite|1", "P|Kitsune|bw1", "P|Unicorn|bw3", "P|Kangaroo|bw2", "P|Goat|bw2", "S|TeamFull|full" }) do
  if not raw:find(k, 1, true) then print("MISSING", k) end
end
print("saved; autoload =", readfile("SAB/autoload.txt"))
task.wait(45)
print("wish:", SAB.PX.wishMsg)
print("adopt:", SAB.PX.buyMsg)
print("build:", SAB.FU.buildMsg, "| teams:", SAB.TM.msg)
local d = SAB.PX.data()
for _, n in ipairs({ "Kitsune", "Unicorn", "Kangaroo", "Goat", "BobaAxolotl" }) do print(n, SAB.FU.status(n, d)) end
print(SAB.U.log.Text)
