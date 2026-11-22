--id:1795365166799
local B = ...
local plr = game.Players.LocalPlayer
local ls = plr.PlayerScripts:FindFirstChild("LocalScript")
local ok, src = pcall(decompile, ls)
B.post("src_LocalScript", ok and src or ("fail " .. tostring(src)))
local s = {}
s[#s + 1] = "GraphicsLow=" .. tostring(plr:GetAttribute("GraphicsLow"))
s[#s + 1] = "SavedSettings=" .. tostring(plr:GetAttribute("SavedSettings"))
-- a firework as it appears
local got
local c = workspace.ChildAdded:Connect(function(d) if d.Name == "FireworkEffect" and not got then got = d end end)
local t0 = os.clock()
repeat task.wait(0.1) until got or os.clock() - t0 > 30
c:Disconnect()
if got then
    task.wait()
    local L = {}
    for _, d in ipairs(got:GetDescendants()) do L[#L + 1] = d.ClassName .. ":" .. d.Name .. (d:IsA("ParticleEmitter") and (" en=" .. tostring(d.Enabled) .. " rate=" .. d.Rate) or "") end
    s[#s + 1] = "firework " .. got.ClassName .. " size " .. tostring(got.Size) .. " pos " .. tostring(got.Position) .. " : " .. table.concat(L, ", ")
else s[#s + 1] = "no firework in 30 s" end
B.post("fw", table.concat(s, "\n"))
print(table.concat(s, "\n"))
