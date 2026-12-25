S.zz_finish_wax = function()
  local sat = 1798308000
  local W = world({ me = "o_oFlame3", best = true, busy = 2, time = sat + 600, fs = { ["SAB/tier_o_oFlame3.txt"] = "4 0 X" }, mods = { AutoRollRules = arr(5) } })
  local T = W.T
  local ws = W.SAB.S.plot:FindFirstChild("WaxStations")
  local prs = {}
  for i, st in ipairs(ws:GetChildren()) do
    st:SetAttribute("PourEnd", TIME + 9000)
    local ph = new("Folder", "SquishyPlaceHolder", st)
    new("Model", i == 1 and "ApplePieButter" or "StarfruitButter", ph)
    local part = new("Part", "Base", ph, { Position = Vector3.new(0, 0, 0) })
    prs[i] = new("ProximityPrompt", "FinishWaxPrompt", part, { Enabled = true, ActionText = "Finish Wax" })
    prs[i]._on = function() W.fin = (W.fin or 0) + 1 st:SetAttribute("HasSquishy", false) end
  end
  W.me:SetAttribute("LuckRange", "15|4")
  T.finishTick() expect(not T.fw.armed and not W.fin, "off by default")
  GENV.SAB_TEAM_FINISHWAX = true
  T.finishTick() CLOCK = CLOCK + 10 T.finishTick()
  expect(not W.fin, "never on a prompt that is not free (Robux)")
  prs[1].ActionText, prs[2].ActionText = "Free Finish Wax", "Free Finish Wax"
  T.finishTick() expect(not W.fin and W.SAB.IX.snapAt ~= nil, "the glaze team first")
  prs[2].ActionText = "Finish Wax" CLOCK = CLOCK + 10
  T.finishTick() expect(not W.fin, "looked at again right before")
  prs[2].ActionText = "Free Finish Wax" CLOCK = CLOCK + 400
  T.finishTick() CLOCK = CLOCK + 10
  expect(T.finishTick() and W.fin == 1 and T.fw.used == 1, "the first butter of the new tier is finished")
  expect(ws:GetChildren()[1]:GetAttribute("HasSquishy") == true, "not the old tier's")
  W.me:SetAttribute("LuckRange", "15|5") W.SAB.IX.disc[T.BEST] = true
  expect(T.finishPick() == nil, "the best one has finished once: no more")
  -- buying, the day before
  local shop = { daily = { { id = "d_finish", kind = "finish", price = 120 } }, list = { { id = "finish", kind = "finish", price = 150 }, { id = "wax10", kind = "perk", price = 1 } } }
  W = world({ me = "o_oFlame3", time = sat - 3600, points = 1000, shop = shop })
  GENV.SAB_TEAM_FINISHWAX = true
  W.T.refreshClan() W.T.finishTick()
  expect(W.bought == "d_finish", "bought with Guild Points (" .. tostring(W.bought) .. ")")
  W = world({ me = "o_oFlame3", time = sat - 3 * 86400, points = 1000, shop = shop })
  GENV.SAB_TEAM_FINISHWAX = true W.T.refreshClan() W.T.finishTick()
  expect(W.bought == nil, "not in the middle of the week")
end
