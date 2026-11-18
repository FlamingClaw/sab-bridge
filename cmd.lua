--id:1794962121809
local B = ...
local SAB = getgenv().SAB
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
tap(SAB.U.tabPet)
task.wait(1)
local n = 0 for _ in pairs(SAB.PX.rows or {}) do n = n + 1 end
print("PETS tab rows:", n, "built", SAB.PX.built)
task.wait(1.2)
print("pets info:", SAB.U.pInfo and SAB.U.pInfo.Text)
print("snail row:", SAB.PX.rows.Snail and SAB.PX.rows.Snail.name.Text)
tap(SAB.U.tabTeam)
task.wait(1.5)
print("TEAMS built:", SAB.TM.built)
print("teams info:", SAB.U.tmInfo.Text)
print("waxes:\n" .. SAB.U.tmList.Text)
tap(SAB.U.tabFarm)
print("log:\n" .. SAB.U.log.Text)
