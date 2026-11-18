--id:1795033718238
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local PX = SAB.PX
local R = game.ReplicatedStorage.Remotes.ClanRequest
local hrp = LP.Character.HumanoidRootPart
local home = hrp.CFrame
local ev = {}
local conns = {}
conns[#conns+1] = LP.AttributeChanged:Connect(function(a) ev[#ev+1] = ("%.2f attr %s=%s"):format(os.clock(), a, tostring(LP:GetAttribute(a)):sub(1, 80)) end)
local ls = LP:FindFirstChild("leaderstats")
for _, v in ipairs(ls and ls:GetChildren() or {}) do conns[#conns+1] = v.Changed:Connect(function(x) ev[#ev+1] = ("%.2f leaderstat %s=%s"):format(os.clock(), v.Name, tostring(x)) end) end
conns[#conns+1] = game.ReplicatedStorage.Remotes.ClanEvent.OnClientEvent:Connect(function(k, ...) ev[#ev+1] = ("%.2f ClanEvent %s %s"):format(os.clock(), tostring(k), B.ser({...}, 2):sub(1, 300)) end)
print("cash now", PX.money())
while SAB.S.busy do task.wait(0.1) end
SAB.S.busy = true
local s = workspace.Plots["1"].WaxStations["6"]
local pos = s.SquishyPlaceHolder.Position
hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 6), pos)
task.wait(0.3)
local t0 = os.clock()
ev[#ev+1] = ("%.2f sending help"):format(t0)
local ok, r = pcall(function() return R:InvokeServer("help", s:GetAttribute("PourOwner"), 6) end)
print("help:", ok, B.ser(r, 1):gsub("\n", " "))
hrp.CFrame = home
SAB.S.busy = false
task.wait(8)
for _, c in ipairs(conns) do c:Disconnect() end
print(table.concat(ev, "\n"))
print("cash after", PX.money())
local st = require(LP.PlayerScripts:FindFirstChild("ClanHandler", true).Data).state
print("clan state keys:", (function() local t = {} for k, v in pairs(st or {}) do t[#t+1] = k .. "=" .. (type(v) == "table" and "{}" or tostring(v)) end return table.concat(t, " ") end)())
