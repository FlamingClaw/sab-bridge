--id:1795370007359
local B = ...
local st = game:GetService("Stats")
local SAB = getgenv().SAB
local pg = game.Players.LocalPlayer.PlayerGui
local function count(root) local n = 0 for _ in ipairs(root:GetDescendants()) do n = n + 1 end return n end
local rows = {}
local tAdd, tRem = 0, 0
local c1 = game.DescendantAdded:Connect(function() tAdd = tAdd + 1 end)
local c2 = game.DescendantRemoving:Connect(function() tRem = tRem + 1 end)
for i = 1, 10 do
    local function cnt(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end
    rows[#rows + 1] = ("%3ds mem %4.0f MB | inst %6d | ws %6d | gui %6d | lua %3.0f MB | adds %6d rem %6d | unseen %d fx %d bb %d watch %d quiet %d dropped %d | fps %.0f"):format(
        math.floor(workspace.DistributedGameTime), st:GetTotalMemoryUsageMb(), st.InstanceCount, count(workspace), count(pg), collectgarbage("count") / 1024,
        tAdd, tRem, cnt(SAB.PF.unseen), cnt(SAB.PF.fx), cnt(SAB.PF.bb), cnt(SAB.PF.watch), cnt(SAB.PF.quiet), SAB.PF.dropped, SAB.PF.fps)
    tAdd, tRem = 0, 0
    task.wait(20)
end
c1:Disconnect() c2:Disconnect()
B.post("memtrend", table.concat(rows, "\n"))
print("done")
