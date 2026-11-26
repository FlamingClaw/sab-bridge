--id:1795689725811
--to:o_oFlame3,FlamedYou2
local T = getgenv().SAB_TEAM
if B.me == "o_oFlame3" then
  local to, ids = T.petsToSend()
  local before = #(getgenv().SAB.PX.data().pets or {})
  local ok = T.tradeTo(to.player, ids)
  task.wait(3)
  print(B.me, "trade to", to.name, "ok", ok, "| pets", before, "->", #(getgenv().SAB.PX.data().pets or {}))
else
  local before = #(getgenv().SAB.PX.data().pets or {})
  task.wait(55)
  print(B.me, "pets", before, "->", #(getgenv().SAB.PX.data().pets or {}), "| got trades", T.pet.got)
end
for i = math.max(1, #T.log - 6), #T.log do if T.log[i]:find("TRADE") then print("  ", T.log[i]) end end
