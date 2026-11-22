--id:1795366630841
local sh = workspace.Plots["5"]:FindFirstChild("SquishyShadows")
local out = { "shadows: " .. tostring(sh) .. " children " .. (sh and #sh:GetChildren() or -1) }
local cnt, old = 0, nil
local adds = 0
local c = sh.ChildAdded:Connect(function() adds = adds + 1 end)
old = hookmetamethod(game, "__newindex", newcclosure(function(self, k, v)
    if cnt < 2 and k == "Parent" and v == sh and not checkcaller() then
        cnt = cnt + 1
        out[#out + 1] = debug.traceback("shadow", 2)
    end
    return old(self, k, v)
end))
task.wait(15)
hookmetamethod(game, "__newindex", old)
pcall(restorefunction, getrawmetatable(game).__newindex)
c:Disconnect()
out[#out + 1] = "shadow children added in 15 s: " .. adds .. " lua-parented seen: " .. cnt
local ex = sh:GetChildren()[1]
if ex then local n = 0 for _ in ipairs(ex:GetDescendants()) do n = n + 1 end out[#out + 1] = "one shadow: " .. ex.Name .. " " .. ex.ClassName .. " parts " .. n end
print(table.concat(out, "\n"))
