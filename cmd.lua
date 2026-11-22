--id:1795369426036
local m = game:GetService("Stats").PerformanceStats.Memory
local out = {}
for i = 1, 9 do
    local u, c, p, ps = m.UntrackedMemory:GetValue(), m.CoreMemory:GetValue(), m.PlaceMemory:GetValue(), m.PlaceScriptMemory:GetValue()
    out[#out + 1] = ("%3ds total %.0f | untracked %.0f core %.0f place %.0f script %.0f | lua %.0f MB | ws %d"):format(math.floor(workspace.DistributedGameTime),
        game:GetService("Stats"):GetTotalMemoryUsageMb(), u, c, p, ps, collectgarbage("count") / 1024, #workspace:GetDescendants())
    task.wait(10)
end
print(table.concat(out, "\n"))
