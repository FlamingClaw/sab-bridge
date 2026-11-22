--id:1795368329121
local st = game:GetService("Stats")
local out = {}
for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
    local ok, mb = pcall(st.GetMemoryUsageMbForTag, st, t)
    out[#out + 1] = t.Name .. "=" .. (ok and ("%.0f"):format(mb) or ("ERR " .. tostring(mb)):sub(1, 60))
end
print(table.concat(out, " | "))
print("total", st:GetTotalMemoryUsageMb(), "join", game.JobId, "uptime", workspace.DistributedGameTime)
local SAB = getgenv().SAB
for i = 1, math.min(8, #SAB.logAll) do print(SAB.logAll[i]) end
