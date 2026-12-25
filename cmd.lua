--id:1798202860791
--to:all
-- read-only: every number attribute, the stack by butter+glaze, pets, teams, weather
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local FU, PX, CFG = SAB.FU, SAB.PX, SAB.CFG
local o = {}
local function add(k, v) o[#o + 1] = k .. "=" .. tostring(v) end
add("t", workspace:GetServerTimeNow())
local at = {}
for k, v in pairs(LP:GetAttributes()) do if type(v) == "number" or type(v) == "boolean" or (type(v) == "string" and #v < 80) then at[#at + 1] = k .. ":" .. tostring(v) end end
table.sort(at) add("ATTR", table.concat(at, ";"))
local wa = {}
for k, v in pairs(workspace:GetAttributes()) do wa[#wa + 1] = k .. ":" .. tostring(v) end
for k, v in pairs(RS:GetAttributes()) do if type(v) ~= "table" then wa[#wa + 1] = "RS." .. k .. ":" .. tostring(v) end end
table.sort(wa) add("WORLD", table.concat(wa, ";"):sub(1, 3000))
local ls = LP:FindFirstChild("leaderstats") local l = {}
if ls then for _, v in ipairs(ls:GetChildren()) do l[#l + 1] = v.Name .. ":" .. tostring(v.Value) end end
add("LS", table.concat(l, ";"))
-- stack
local cnt, n = {}, 0
local plot = T.myPlot and T.myPlot()
local ok, H = pcall(function() return require(LP.PlayerScripts.LocalScript.SquishyHandler) end)
local st = ok and type(H) == "table" and H.SquishyStack
add("stacksrc", type(st))
if type(st) == "table" then
  local SI = require(RS.Modules.StackIncome)
  add("base", SI.getStackBase(st)) add("best", SI.getBest(st))
  for _, e in ipairs(st) do
    local mw = e:GetAttribute("MadeWith") or ""
    local k = e.Name .. "/" .. tostring(e:GetAttribute("Glaze") or "") .. (tostring(mw):find("|", 1, true) and "/signed" or "")
    cnt[k] = (cnt[k] or 0) + 1 n = n + 1
  end
end
local c = {} for k, v in pairs(cnt) do c[#c + 1] = k .. "x" .. v end table.sort(c)
add("STACK" .. n, table.concat(c, ";"))
local d = PX.data() or {}
local by, pc = {}, {}
for _, p in ipairs(d.pets or {}) do by[tostring(p.id)] = p local k = (p.variant or "") .. p.name pc[k] = (pc[k] or 0) + 1 end
local function nm(id) local p = by[tostring(id)] return p and ((p.variant or "") .. p.name) or "?" end
local function lst(t) local x = {} for _, id in ipairs(t or {}) do x[#x + 1] = nm(id) end return table.concat(x, ",") end
c = {} for k, v in pairs(pc) do c[#c + 1] = k .. "x" .. v end table.sort(c)
add("PETS", table.concat(c, ";")) add("slots", d.slots) add("WORN", lst(d.equipped))
for i, t in ipairs(d.teams or {}) do add("TEAM" .. i .. ":" .. tostring(t.name), lst(t.pets)) end
add("CFGT", table.concat({ tostring(CFG.TeamNormal), tostring(CFG.TeamFull), tostring(CFG.TeamGlaze), tostring(CFG.TeamWax), "AutoBuild", tostring(CFG.AutoBuild) }, ","))
local dk = {} for k, v in pairs(d) do if type(v) ~= "table" then dk[#dk + 1] = k .. ":" .. tostring(v) end end add("DKEYS", table.concat(dk, ";"))
add("TMmsg", SAB.TM and SAB.TM.msg)
B.post("state", table.concat(o, "\n"))
print(B.me, "inc", LP:GetAttribute("IncomePerSecond"), "stack", n)
