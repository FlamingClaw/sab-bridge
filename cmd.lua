--id:1797126259535
--to:all
local S = game:GetService("Stats")
local f = 0 local c = game:GetService("RunService").Heartbeat:Connect(function() f = f + 1 end) task.wait(3) c:Disconnect()
local snd = 0 for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("Sound") and d.IsPlaying and d.Volume > 0 then snd = snd + 1 end end
local gfx = "?" pcall(function() gfx = math.floor(S:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)) end)
print(B.me, "mem", math.floor(S:GetTotalMemoryUsageMb()), "texMB", gfx, "fps", math.floor(f / 3), "sounds", snd, "hud", tostring(getgenv().SAB.CFG.HideHud))
