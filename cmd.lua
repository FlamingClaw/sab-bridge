--id:1795690038901
--to:o_oFlame3
local T = getgenv().SAB_TEAM
for _, s in ipairs(T.peers()) do
  print(("%s fresh=%s st=%s free=%s hold=[%s] cash=%.3g upmax=%s trading=%s wait=%d want=%s"):format(s.name, tostring(s.fresh), tostring(s.stations), tostring(s.free), tostring(s.holding), tonumber(s.cash) or -1, tostring(s.upmax), tostring(s.trading), math.floor((T.feed.wait[s.name] or 0) - os.clock()), tostring(s.want)))
end
print("globalWait", math.floor((T.feed.globalWait or 0) - os.clock()), "| held", game:GetService("Players").LocalPlayer:GetAttribute("SquishyEquipped"))
for i = math.max(1, #T.log - 10), #T.log do print("  ", T.log[i]) end
