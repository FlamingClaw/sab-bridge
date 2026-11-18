--id:1794961857038
local B = ...
local SAB = getgenv().SAB
local t0 = os.clock()
local c0 = SAB.S.crates
while os.clock() - t0 < 500 do
  if SAB.S.crates > c0 then task.wait(8) break end
  task.wait(2)
end
print(string.format("waited %.0fs, crates %d -> %d, nearFails %s", os.clock() - t0, c0, SAB.S.crates, tostring(SAB.CRATE.nearFails)))
print(SAB.U.log.Text)
