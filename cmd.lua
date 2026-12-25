--id:1798203913910
--to:trashgame6o9
-- pure calculation on the main (nothing worn or saved): FU.best with and without the server-wide gifts, plus every pet it owns
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local FU, PX, CFG = SAB.FU, SAB.PX, SAB.CFG
local LP = game:GetService("Players").LocalPlayer
local d = PX.data()
local list = FU.owned(d)
local function nm(id) for _, p in ipairs(d.pets) do if tostring(p.id) == tostring(id) then return (p.variant or "") .. p.name end end end
local st0 = FU.stats
local gift = { socialIncome = 0.175, socialWax = 0.35, socialLuck = 4 }
local out = {}
local function run(tag, g)
  FU.stats = g and function(l) local s, soc, hk, cos = st0(l) for k, v in pairs(g) do soc[k] = math.max(soc[k] or 0, v) end return s, soc, hk, cos end or st0
  for _, r in ipairs({ "farm", "full", "glaze", "wax" }) do
    local ok, ids, sc = pcall(FU.best, r, list, FU.slots())
    local l = {} for _, id in ipairs(ok and ids or {}) do l[#l + 1] = nm(id) or "?" end table.sort(l)
    out[#out + 1] = ("%s %s %.4f [%s]"):format(tag, r, tonumber(sc) or 0, ok and table.concat(l, ",") or tostring(ids))
  end
end
local ok, e = pcall(function()
  run("now", nil)
  run("gifts3", gift)
  run("gifts2", { socialIncome = 0.175, socialWax = 0.35 })
end)
FU.stats = st0
FU.rsCache, FU.rsN = {}, 0
print(B.me, tostring(ok), tostring(e or ""), "FarmSpeed", tostring(CFG.FarmSpeed), "HugeFirst", tostring(CFG.HugeFirst), "\n" .. table.concat(out, "\n"))
