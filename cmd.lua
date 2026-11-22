--id:1795365595232
local B = ...
local out = {}
out[#out + 1] = ("StreamingEnabled %s target %s min %s"):format(tostring(workspace.StreamingEnabled), tostring(pcall(function() return workspace.StreamingTargetRadius end) and workspace.StreamingTargetRadius), tostring(pcall(function() return workspace.StreamingMinRadius end) and workspace.StreamingMinRadius))
local users = {}
for _, root in ipairs({ game.Players.LocalPlayer.PlayerScripts, game:GetService("ReplicatedStorage") }) do
    for _, s in ipairs(root:GetDescendants()) do
        if s:IsA("ModuleScript") or s:IsA("LocalScript") then
            local ok2, b = pcall(getscriptbytecode, s)
            if ok2 and type(b) == "string" and (b:find("StackIncomeBoard", 1, true) or b:find("Leaderboards", 1, true) or b:find("ClanBoard", 1, true) or b:find("BestClansBoard", 1, true)) then users[#users + 1] = s:GetFullName() end
        end
    end
end
out[#out + 1] = "board scripts: " .. table.concat(users, ", ")
local sg = workspace.Leaderboards.StackIncomeBoard:FindFirstChild("Screen") and workspace.Leaderboards.StackIncomeBoard.Screen:FindFirstChildWhichIsA("SurfaceGui")
if sg then
    local n = 0 for _ in ipairs(sg:GetDescendants()) do n = n + 1 end
    out[#out + 1] = "board gui descendants " .. n .. " enabled " .. tostring(sg.Enabled)
    -- who parents new things into it
    local who, cnt = {}, 0
    local old
    old = hookmetamethod(game, "__newindex", function(self, k, v)
        if k == "Parent" and typeof(v) == "Instance" and cnt < 3 and not checkcaller() and (v == sg or v:IsDescendantOf(sg)) then
            cnt = cnt + 1
            who[#who + 1] = debug.traceback("board", 2)
        end
        return old(self, k, v)
    end)
    local adds = 0
    local c = sg.DescendantAdded:Connect(function() adds = adds + 1 end)
    task.wait(10)
    hookmetamethod(game, "__newindex", old)
    c:Disconnect()
    out[#out + 1] = "adds in 10s: " .. adds .. " lua-parented: " .. cnt
    for _, t in ipairs(who) do out[#out + 1] = t end
end
B.post("board", table.concat(out, "\n"))
print(table.concat(out, "\n"))
