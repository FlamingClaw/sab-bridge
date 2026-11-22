--id:1795358547365
local B = ...
local RunS = game:GetService("RunService")
local SAB = getgenv().SAB
local cls = {}
for _, d in ipairs(workspace:GetDescendants()) do local c = d.ClassName cls[c] = (cls[c] or 0) + 1 end
local t = {} for c, n in pairs(cls) do if n >= 50 or c:find("Particle") or c:find("Beam") or c:find("Trail") or c:find("Sound") or c:find("Light") or c:find("Animat") or c:find("Billboard") then t[#t + 1] = { c, n } end end
table.sort(t, function(a, b) return a[2] > b[2] end)
local L = {} for _, e in ipairs(t) do L[#L + 1] = e[1] .. "=" .. e[2] end
print("workspace classes:", table.concat(L, " "))
local pe, peOn = 0, 0 for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("ParticleEmitter") then pe = pe + 1 if d.Enabled then peOn = peOn + 1 end end end
print("particles", pe, "enabled", peOn)
local function conns(sig, name)
  local ok, cs = pcall(getconnections, sig)
  if not ok then print(name, "getconnections failed") return end
  local by = {}
  for _, c in ipairs(cs) do
    local src = "?"
    pcall(function() local f = c.Function if f then local s = getfenv(f).script src = s and s:GetFullName() or "nil-script" end end)
    by[src] = (by[src] or 0) + 1
  end
  local o = {} for s, n in pairs(by) do o[#o + 1] = n .. "x " .. s end table.sort(o)
  print(name, #cs, "\n   " .. table.concat(o, "\n   "))
end
conns(RunS.RenderStepped, "RenderStepped")
conns(RunS.Heartbeat, "Heartbeat")
conns(RunS.Stepped, "Stepped")
local cam = workspace.CurrentCamera local cc = {} for _, d in ipairs(cam:GetChildren()) do cc[#cc + 1] = d.Name .. ":" .. d.ClassName end print("camera kids:", #cc, table.concat(cc, " ", 1, math.min(#cc, 20)))
local pg = game.Players.LocalPlayer.PlayerGui local n = 0 for _ in ipairs(pg:GetDescendants()) do n = n + 1 end print("PlayerGui objects", n)
print("fps", SAB.PF.fps, "mem", SAB.PF.mem, "| Lite", SAB.CFG.Lite, "HideHud", SAB.CFG.HideHud, "NoRender", SAB.CFG.NoRender, "FpsCap", SAB.CFG.FpsCap, "HideBases", SAB.CFG.HideBases, "HideMine", SAB.CFG.HideMine)
local q = settings().Rendering.QualityLevel print("quality", q, "| graphics", UserSettings():GetService("UserGameSettings").SavedQualityLevel)
