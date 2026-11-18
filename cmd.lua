--id:1794962706295
local B = ...
local RunS = game:GetService("RunService")
local function fps(secs)
  local f, t0, worst, last = 0, os.clock(), 0, os.clock()
  local c = RunS.RenderStepped:Connect(function() f = f + 1 local n = os.clock() worst = math.max(worst, n - last) last = n end)
  task.wait(secs or 5)
  c:Disconnect()
  return f / (os.clock() - t0), worst
end
local a, w = fps() print(string.format("farm running: %.1f fps (worst frame %.0f ms)", a, w * 1000))
local G = getgenv()
G.SAB_KILL()
task.wait(1)
a, w = fps() print(string.format("farm killed: %.1f fps (worst %.0f ms)", a, w * 1000))
-- game GUI hidden (MainGui screen)
local pg = game.Players.LocalPlayer.PlayerGui
local off = {}
for _, g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "SAB_Bridge" then off[#off+1] = g g.Enabled = false end end
a, w = fps() print(string.format("farm killed + game screens hidden (%d): %.1f fps (worst %.0f ms)", #off, a, w * 1000))
for _, g in ipairs(off) do g.Enabled = true end
loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))()
task.wait(4)
a, w = fps() print(string.format("farm back: %.1f fps (worst %.0f ms)  running=%s", a, w * 1000, tostring(G.SAB and G.SAB.S.running)))
print("mem", game:GetService("Stats"):GetTotalMemoryUsageMb(), "lua heap KB", gcinfo())
