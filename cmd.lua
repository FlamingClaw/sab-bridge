--id:1795977629709
--to:all
-- live: the running CHURN's plan becomes every team of Huges (CHURN v30 DreamAllHuge, until the next load)
local SAB = getgenv().SAB
local FU, PX, CFG = SAB.FU, SAB.PX, SAB.CFG
CFG.DreamAllHuge = true
FU.dream = function()
  local I = PX.info()
  if not (I and type(I.Pets) == "table") then return nil end
  local slots = FU.slots()
  local sig = FU.needFor("") .. "|" .. FU.needFor("Big") .. "|" .. slots .. "|" .. CFG.TeamNormal .. CFG.TeamFull .. CFG.TeamGlaze .. CFG.TeamWax .. tostring(CFG.DreamAllHuge)
  if FU.dreamSig == sig and FU.dreamT then return FU.dreamT end
  if FU.dreaming then return FU.dreamT end
  FU.dreaming = true
  local ok = pcall(function()
    local kinds = {}
    for _, name in ipairs(PX.order()) do
      for _, v in ipairs(CFG.DreamAllHuge ~= false and { "Huge" } or { "", "Big", "Huge" }) do kinds[#kinds + 1] = { name = name, variant = v, n = slots, ids = {} } end
    end
    local want, teams = {}, {}
    for _, r in ipairs(FU.ROLES) do
      if CFG[r[1]] ~= "" then
        local chosen, sc = FU.bestKinds(r[2], kinds, slots, nil, { [""] = 1, Big = FU.unit("Big"), Huge = FU.unit("Huge") })
        local cnt, names = {}, {}
        for _, k in ipairs(chosen) do cnt[k] = (cnt[k] or 0) + 1 end
        for k, c in pairs(cnt) do
          local e = kinds[k]
          want[e.name] = want[e.name] or { [""] = 0, Big = 0, Huge = 0 }
          want[e.name][e.variant] = math.max(want[e.name][e.variant], c)
          names[#names + 1] = (c > 1 and (c .. "x ") or "") .. PX.nice(e.name, e.variant)
        end
        table.sort(names)
        teams[#teams + 1] = { role = r[2], team = CFG[r[1]], names = names, score = sc }
      end
    end
    FU.dreamT, FU.dreamTeams, FU.dreamSig = want, teams, sig
  end)
  FU.dreaming = false
  if not ok then FU.dreamSig = nil end
  return FU.dreamT
end
FU.dreamSig = nil
local plan
for _ = 1, 40 do plan = FU.dream() if plan and FU.dreamSig then break end task.wait(0.5) end
local small = 0
for _, g in pairs(plan or {}) do small = small + (g[""] or 0) + (g.Big or 0) end
local tl = {}
for _, t in ipairs(FU.dreamTeams or {}) do tl[#tl + 1] = t.role .. ": " .. table.concat(t.names, ", ") end
local T = getgenv().SAB_TEAM
if T and T.econ then T.econ.dirty = true end
print(B.me, "plan Huges only:", tostring(small == 0), "| " .. table.concat(tl, " | "))
