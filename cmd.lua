--id:1795410514361
local SAB = getgenv().SAB
local plr = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local PF, FU, PX, IX, TM = SAB.PF, SAB.FU, SAB.PX, SAB.IX, SAB.TM
local function cnt(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end
-- our station attributes
local st = SAB.S.plot.WaxStations:GetChildren()[1]
local a = {} for k in pairs(st:GetAttributes()) do a[#a + 1] = k end table.sort(a)
local ph = st:FindFirstChild("SquishyPlaceHolder", true)
local b = {} if ph then for k in pairs(ph:GetAttributes()) do b[#b + 1] = k end table.sort(b) end
print("station attrs: " .. table.concat(a, " ") .. " | placeholder: " .. table.concat(b, " "))
local pen = RS.PetMeadowSpawns
local pa = {} for k, v in pairs(pen:GetAttributes()) do pa[#pa + 1] = k .. "=" .. tostring(v):sub(1, 120) end
print("pen attrs: " .. table.concat(pa, " | "))
local I = PX.info()
print(("PetInfo: fuseNeed %s HugeCaps %s boostValue %s wishPrice %s maxStacks %s pets %d"):format(type(I.fuseNeed), type(I.HugeCaps), type(I.boostValue), type(I.wishPrice), tostring(I.Wish and I.Wish.maxStacks), cnt(I.Pets)))
print(("patches: fireworks %s | culler frozen %s | roll reel off %d | walker %s | calmed %d | quiet %d | lights held %d | boards out %s"):format(
    tostring(PF.ceOld ~= nil), tostring(PF.tc ~= nil and PF.tc.old ~= nil), cnt(PF.reel), tostring(PF.wkOld ~= nil), #PF.calmed, cnt(PF.quiet), cnt(PF.lit), tostring(workspace:FindFirstChild("Leaderboards") == nil)))
print("need", FU.need(), FU.needFor("Big"), "slots", FU.slots(), "plan", FU.dreamT ~= nil, "| fuse", FU.fuseMsg, "| build", FU.buildMsg)
print("AR rules:", tostring(IX.rulesNow), "| ix:", IX.msg)
print("wish:", PX.wishMsg, "| adopt:", PX.buyMsg)
print("team on:", tostring(TM.current), "| reason:", SAB.S.reason, "| fps", math.floor(PF.fps), "mem", PF.mem)
local errs = 0
for _, l in ipairs(SAB.logAll) do if l:find("ERR") or l:find("failed") then errs = errs + 1 print("  !! " .. l) end end
print("log lines", #SAB.logAll, "errors", errs)
for i = math.max(1, #SAB.logAll - 25), #SAB.logAll do print(SAB.logAll[i]) end
