--id:1794961766108
local B = ...
local SAB = getgenv().SAB
local t0 = os.clock()
local c0 = SAB.S.crates
while os.clock() - t0 < 420 do
  local lg = SAB.U.log.Text
  if SAB.S.crates > c0 or lg:find("crate:", 1, true) or lg:find("OPENED", 1, true) then break end
  task.wait(2)
end
task.wait(3)
print(string.format("waited %.0fs, crates %d -> %d, nearFails %s", os.clock() - t0, c0, SAB.S.crates, tostring(SAB.CRATE.nearFails)))
print(SAB.U.log.Text)
