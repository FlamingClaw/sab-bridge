--id:1795688820004
--to:o_oFlame3
local T = getgenv().SAB_TEAM
for _, s in ipairs(T.peers()) do
  print(("%s fresh=%s player=%s role=%s stations=%s free=%s holding=[%s] cash=%s upmax=%s want=[%s] wait=%s"):format(s.name, tostring(s.fresh), tostring(s.player ~= nil), tostring(s.role), tostring(s.stations), tostring(s.free), tostring(s.holding), tostring(s.cash), tostring(s.upmax), tostring(s.want), tostring(math.floor((T.feed.wait[s.name] or 0) - os.clock()))))
end
print("globalWait", math.floor((T.feed.globalWait or 0) - os.clock()), "| mode", T.mode)
for i = math.max(1, #T.log - 14), #T.log do print("  ", T.log[i]) end
