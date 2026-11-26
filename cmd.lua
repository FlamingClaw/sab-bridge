--id:1795712677792
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
print("held", LP:GetAttribute("SquishyEquipped"), "| feed.on", T.feed.on, "| globalWait", math.floor((T.feed.globalWait or 0) - os.clock()), "| heldSince", T.feed.heldSince and math.floor(os.clock() - T.feed.heldSince), "| tr.active", T.tr.active, T.tr.role)
for _, s in ipairs(T.peers()) do
  print(("  %s fresh=%s player=%s role=%s st=%s free=%s hold=[%s] upmax=%s wait=%d trading=%s"):format(s.name, tostring(s.fresh), tostring(s.player ~= nil), tostring(s.role), tostring(s.stations), tostring(s.free), tostring(s.holding), tostring(s.upmax), math.floor((T.feed.wait[s.name] or 0) - os.clock()), tostring(s.trading)))
end
for i = math.max(1, #T.log - 8), #T.log do print("  log", T.log[i]) end
