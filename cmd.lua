--id:1795644445943
--to:PINKYSAYSG
local SAB = getgenv().SAB
local r = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction
local function prog() local st = r:InvokeServer("state") for _, q in ipairs(st.quests) do if q.kind == "pull" then return q.progress end end end
local p, w = SAB.QX.lever()
local LP = game:GetService("Players").LocalPlayer
local hrp = LP.Character.HumanoidRootPart
local d0 = (hrp.Position - w.Position).Magnitude
print(B.me, "pull progress before", prog(), "| dist to lever", math.floor(d0), "max", p.MaxActivationDistance, "hold", p.HoldDuration, "enabled", p.Enabled, "| fps", math.floor(SAB.PF.fps))
SAB.S.running = false  -- hold the farm for this test
task.wait(0.5)
hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4)
task.wait(0.5)
-- method 1: hold
pcall(function() p:InputHoldBegin() end) task.wait(p.HoldDuration + 0.2) pcall(function() p:InputHoldEnd() end)
task.wait(3)
print("after hold:", prog())
-- method 2: fireproximityprompt
local ok = pcall(fireproximityprompt, p)
task.wait(3)
print("after fireproximityprompt (" .. tostring(ok) .. "):", prog())
SAB.S.running = true
