--id:1797121350293
--to:all
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local RunS = game:GetService("RunService") local Stats = game:GetService("Stats")
local f = 0 local c = RunS.Heartbeat:Connect(function() f = f + 1 end) task.wait(5) c:Disconnect()
local cfg = {} for k, v in pairs(SAB.CFG) do local l = k:lower() if l:find("fps") or l:find("lite") or l:find("render") or l:find("3d") or l:find("gfx") or l:find("quiet") or l:find("strip") or l:find("cap") then cfg[#cfg+1] = k .. "=" .. tostring(v) end end table.sort(cfg)
local mem = Stats:GetTotalMemoryUsageMb()
local parts = 0 for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then parts = parts + 1 end end
local gui = 0 for _, d in ipairs(LP.PlayerGui:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then gui = gui + 1 end end
local r3d = "?" pcall(function() r3d = tostring(RunS:IsRunning()) end)
local q = "?" pcall(function() q = tostring(settings().Rendering.QualityLevel) end)
local fc = "?" pcall(function() fc = tostring(getfpscap and getfpscap()) end)
print(B.me, ("hb %.1f/s"):format(f / 5), "fpscap", fc, "mem", math.floor(mem), "parts", parts, "visibleGui", gui, "quality", q, "| cfg", table.concat(cfg, ","):sub(1, 400))
