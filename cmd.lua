--id:1798205239400
--to:trashgame6o9
-- trashgame6o9 only. ARM = "A" (glaze team at placing and finish) / "B" (wax team at placing, glaze team at finish)
if B.me ~= "trashgame6o9" then print("no") return end
local ARM, SECS = "B", 600
local G = getgenv()
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local SAB = G.SAB
if G.INC_EP then G.INC_EP.alive = false task.wait(0.5) end
local E = { alive = true, arm = ARM, t0 = os.clock(), log = {}, prevGP = G.SAB_GLAZEPLACE }
G.INC_EP = E
G.SAB_GLAZEPLACE = (ARM == "A") and true or nil
local EP = { cake = true, orange = true, macaron = true, grape = true, popcorn = true, muffin = true }
local NM = { CakeButter = 1, OrangeButter = 1, MacaronButter = 1, GrapeButter = 1, PopcornButter = 1, MuffinButter = 1 }
function E.count()
  local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
  local g, n, s = 0, 0, {}
  if ok and type(v) == "table" and v.state then for _, e in ipairs(v.state.stored or {}) do if NM[e.name] and not e.unwaxed then local c = tonumber(e.count) or 1 n = n + c if (e.glaze or "") ~= "" then g = g + c s[#s + 1] = e.name .. "/" .. e.glaze .. "x" .. c end end end end
  return n, g, table.concat(s, ",")
end
E.n0, E.g0, E.s0 = E.count()
E.place, E.fin = 0, 0
local seen, old, nold = {}, {}, 0
for _, w in ipairs(SAB.TM.list or {}) do if NM[w.name] and w.id then old[w.id] = true nold = nold + 1 end end
E.old = nold
SAB.IX._incWant = SAB.IX._incWant or SAB.IX.want
SAB.IX.want = function(k, ...) if E.alive and E.open and EP[k] and G.INC_EP == E then return true end return SAB.IX._incWant(k, ...) end
task.spawn(function()
  while E.alive and G.INC_EP == E do
    pcall(function()
      local gb = LP:GetAttribute("PetGlazeBonus") or 0
      local free = (tonumber(LP:GetAttribute("WaxStations")) or 24) - (tonumber(LP:GetAttribute("WaxingCount")) or 24)
      local open = os.clock() - E.t0 < SECS and free > 0
      if open then for k in pairs(EP) do SAB.CFG.Targets[k] = true end elseif E.open then for k in pairs(EP) do SAB.CFG.Targets[k] = nil end end
      E.open = open
      local live = {}
      for _, w in ipairs(SAB.TM.list or {}) do
        if NM[w.name] and w.id then live[w.id] = true
          if not seen[w.id] then seen[w.id] = { gb = math.max(gb, E.last or 0) } E.place = E.place + 1 E.log[#E.log + 1] = ("P%.2f"):format(seen[w.id].gb) end
        end
      end
      for id, s in pairs(seen) do if not live[id] and not s.done then s.done = true E.fin = E.fin + 1 if old[id] then nold = nold - 1 if nold == 0 then task.delay(3, function() E.n0, E.g0, E.s0 = E.count() E.finAt = E.fin E.log[#E.log + 1] = "BASE" end) end end E.log[#E.log + 1] = ("F%.2f"):format(math.max(gb, E.last or 0)) end end
      E.last = gb
    end)
    if os.clock() - E.t0 > SECS + 420 then E.alive = false end
    task.wait(0.25)
  end
  if G.INC_EP == E then for k in pairs(EP) do SAB.CFG.Targets[k] = nil end SAB.IX.want = SAB.IX._incWant end
end)
print(B.me, "arm", ARM, "stored epics", E.n0, "glazed", E.g0)
