--id:1797104045621
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService") local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local hrp = LP.Character.HumanoidRootPart
local back = hrp.CFrame
SAB.S.running = false
task.wait(0.3)
hrp.CFrame = CFrame.new(-49, 306, 4215.5)
task.wait(1.5)
local ok, v = pcall(function() return RS.Remotes.WrappingAction:InvokeServer("wrap", { name = "BlueberryPieButter", amount = 25 }) end)
local s = ok and HS:JSONEncode(v) or tostring(v)
hrp.CFrame = back
SAB.S.running = true
print(B.me, "wrap", ok, s:gsub('"rows":%b[]', '"rows":[..]'):sub(1, 600), "Snowflakes", LP:GetAttribute("Snowflakes"))
