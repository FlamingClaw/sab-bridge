--id:1798203233377
--to:trashgame6o9
-- trashgame6o9 only: glaze team while placing (own in-memory flag) + an observer (1 s poll of the wax list)
if B.me ~= "trashgame6o9" then print("not here") return end
local LP = game:GetService("Players").LocalPlayer
local SAB = getgenv().SAB
if getgenv().INC_OBS then getgenv().INC_OBS.alive = false end
local O = { alive = true, place = {}, fin = {}, seen = {}, t0 = workspace:GetServerTimeNow(), was = getgenv().SAB_GLAZEPLACE }
getgenv().INC_OBS = O
getgenv().SAB_GLAZEPLACE = true
for _, w in ipairs(SAB.TM.list or {}) do if w.id then O.seen[w.id] = { st = w.st, old = true, ends = w.ends } end end
local function snap(st)
  local a = {} for k, v in pairs(st:GetAttributes()) do if k ~= "Helpers" then a[#a + 1] = k .. ":" .. tostring(v):sub(1, 24) end end table.sort(a)
  local kids = {} for _, c in ipairs(st:GetChildren()) do kids[#kids + 1] = c.Name end
  local g, txt = st:FindFirstChild("GlazeAheadGui", true), ""
  if g then for _, d in ipairs(g:GetDescendants()) do if d:IsA("TextLabel") or d:IsA("ImageLabel") then txt = txt .. (d:IsA("TextLabel") and d.Text or d.Image) .. "/" end end end
  return (g and "AHEAD[" .. txt .. "] " or "") .. table.concat(a, ";") .. " kids:" .. table.concat(kids, ",")
end
task.spawn(function()
  while O.alive do
    pcall(function()
      local gb, gu = LP:GetAttribute("PetGlazeBonus"), LP:GetAttribute("PetGlazeUp")
      O.gb = gb
      local live = {}
      for _, w in ipairs(SAB.TM.list or {}) do
        if w.id then live[w.id] = true
          if not O.seen[w.id] then
            local e = { st = w.st, name = w.name, at = workspace:GetServerTimeNow(), gb = gb, prev = O.lastgb, ends = w.ends }
            O.seen[w.id] = e O.place[#O.place + 1] = e
            task.delay(4, function() pcall(function() e.snap = snap(w.st) end) end)
          end
        end
      end
      for id, e in pairs(O.seen) do if not live[id] and not e.done then e.done = workspace:GetServerTimeNow() e.fgb = gb O.fin[#O.fin + 1] = e end end
      O.lastgb = gb
    end)
    task.wait(1)
  end
end)
print(B.me, "observer on, place team", SAB.TM.placeTeam(), "free/total", "waxing", LP:GetAttribute("WaxingCount"))
