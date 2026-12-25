--id:1798204347183
--to:trashgame6o9
-- trashgame6o9: wear Nebula + 2 Unicorns for a few seconds, read the game's own "Away money", put the farm team back
if B.me ~= "trashgame6o9" then print("no") return end
local SAB = getgenv().SAB local FU, PX, TM = SAB.FU, SAB.PX, SAB.TM
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local d = PX.data()
local was = {} for _, id in ipairs(d.equipped or {}) do was[#was + 1] = id end
local by = {} for _, p in ipairs(d.pets) do if p.variant == "Huge" then by[p.name] = by[p.name] or {} table.insert(by[p.name], p.id) end end
local function stat()
  local r = RS.Remotes.GetStats:InvokeServer() local o = {}
  for _, g in ipairs(r.groups or r) do if g.key == "Away" or g.key == "Glaze" then local s = {} for _, x in ipairs(g.sources) do s[#s + 1] = tostring(x.name) .. " " .. tostring(x.value) end o[#o + 1] = g.key .. " total " .. tostring(g.total) .. " (" .. table.concat(s, "; ") .. ")" end end
  o[#o + 1] = "offMult " .. tostring(LP:GetAttribute("PetOfflineMult")) .. " OfflineBoosts " .. tostring(LP:GetAttribute("OfflineBoosts"))
  return table.concat(o, " | ")
end
local out = {}
TM.editing, TM.editingSince = true, (type(tick) == "function" and tick or os.clock)()
local ok, e = pcall(function()
  local t0 = os.clock()
  out[#out + 1] = "wear " .. tostring(FU.wear({ by.NebulaSeahorse[1], by.Unicorn[1], by.Unicorn[2] })) .. (" %.1fs"):format(os.clock() - t0)
  task.wait(1) out[#out + 1] = stat()
  out[#out + 1] = "wear2 " .. tostring(FU.wear({ by.NebulaSeahorse[1], by.NebulaSeahorse[2], by.Unicorn[2] }))
  task.wait(1) out[#out + 1] = stat()
end)
local back = FU.wear(was)
TM.editing, TM.nextTry = false, 0
print(B.me, tostring(ok), tostring(e or ""), "restored", tostring(back), "\n" .. table.concat(out, "\n"))
