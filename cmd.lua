--id:1796709930378
--to:FlamedYou2
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local p = SAB.QX.lever()
local seq, last = {}, nil
local t0, pl = os.clock(), T.dp.pulls
local rs = SAB.S.plot:FindFirstChild("RolledSquishy")
while os.clock() - t0 < 15 do
  local st = (p.Enabled and "E" or "d") .. (rs:GetChildren()[1] and "P" or "_") .. (SAB.S.busy and "B" or "-") .. (T.dp.pulls ~= pl and "!" or "")
  pl = T.dp.pulls
  if st ~= last then seq[#seq + 1] = ("%.1f%s"):format(os.clock() - t0, st) last = st end
  task.wait(0.05)
end
print(B.me, table.concat(seq, " "))
