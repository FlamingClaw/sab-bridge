--id:1796954171294
--to:Trashgame6o9o
local RS = game:GetService("ReplicatedStorage") local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local P = SAB.S.plot local piv = P:GetPivot().Position
local hrp = LP.Character.HumanoidRootPart
pcall(function() LP:RequestStreamAroundAsync(piv) end)
hrp.CFrame = CFrame.new(piv + Vector3.new(0, 8, 0))
task.wait(3)
local r, done = nil, false
task.spawn(function() local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end) r = ok and type(v) or "err" done = true end)
local t0 = os.clock() while not done and os.clock() - t0 < 12 do task.wait(0.2) end
local lv = P:FindFirstChild("Lever")
print(B.me, "home dist", math.floor((hrp.Position - piv).Magnitude), "lever wheel", tostring(lv and lv:FindFirstChild("Wheel") ~= nil), "stack remote", tostring(r))
