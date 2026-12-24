--id:1798114675428
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
local RunS, LP = game:GetService("RunService"), game.Players.LocalPlayer
local function f1(x) return ("%.1f"):format(x) end
-- frames: worst gaps over 12 s, together with the bridge polling (its own loop goes on)
local r, last, gaps, t0 = 0, os.clock(), {}, os.clock()
local c = RunS.RenderStepped:Connect(function() r = r + 1 local n = os.clock() gaps[#gaps + 1] = (n - last) * 1000 last = n end)
task.wait(12) c:Disconnect()
table.sort(gaps, function(a, b) return a > b end)
local g = {} for i = 1, 8 do g[i] = f1(gaps[i] or 0) end
print(B.me, "render", f1(r / (os.clock() - t0)), "PF.fps", f1(SAB.PF.fps), "getfpscap", tostring(getfpscap and getfpscap()), "CFG", SAB.CFG.FpsCap, "| longest frames ms", table.concat(g, " "), "| client age s", math.floor(time()), "NightSeats", workspace:FindFirstChild("NightSeats") ~= nil)
-- how long one HTTP call holds the main thread
local function sync(name, fn)
  local a = os.clock() local done
  task.spawn(function() pcall(fn) done = os.clock() end)
  local b = os.clock()
  local t1 = os.clock() while not done and os.clock() - t1 < 15 do task.wait() end
  print(("  %s: holds the thread %.1f ms, whole call %.0f ms"):format(name, (b - a) * 1000, ((done or os.clock()) - a) * 1000))
end
local req = request or http_request
for i = 1, 3 do sync("request " .. i, function() req({ Url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/loader.lua", Method = "GET" }) end) task.wait(0.5) end
sync("HttpGet", function() return game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/loader.lua?t=" .. tostring(tick())) end)
-- files
local a = os.clock() local fs = listfiles("SAB/team") local b = os.clock()
local nacc = 0 for _, f in ipairs(fs) do if tostring(f):match("%.txt$") then nacc = nacc + 1 end end
local p0 = os.clock() local P = T.peers() local p1 = os.clock()
local fresh = 0 for _, s in ipairs(P) do if s.fresh then fresh = fresh + 1 end end
local k0 = os.clock() T.serverKind() local k1 = os.clock()
print(("  listfiles %.2f ms (%d files, %d txt) | peers() %.2f ms -> %d accounts, %d fresh | serverKind %.2f ms"):format((b - a) * 1000, #fs, nacc, (p1 - p0) * 1000, #P, fresh, (k1 - k0) * 1000))
-- count peers() calls over 24 s (a counting wrapper, put back)
local orig, n, tot = T.peers, 0, 0
local wrap = function(...) n = n + 1 local x = os.clock() local res = orig(...) tot = tot + os.clock() - x return res end
T.peers = wrap
task.wait(24)
if T.peers == wrap then T.peers = orig end
print(("  peers() calls in 24 s: %d, %.1f ms/s"):format(n, tot * 1000 / 24))
-- per-instance cost of the boot strip, on a sample, without touching anything
local ss = LP.PlayerGui:GetDescendants()
local m = math.min(5000, #ss)
local s0 = os.clock()
for i = 1, m do local d = ss[i] pcall(function() local cn = d.ClassName if cn == "Sound" then elseif cn == "Zzz" then elseif cn == "Decal" or cn == "Texture" then end end) end
local s1 = os.clock()
print(("  strip read-only cost %.2f us each; PlayerGui %d, instances %s"):format((s1 - s0) * 1e6 / m, #ss, tostring(game:GetService("Stats").InstanceCount)))
-- dev console open?
pcall(function() local d = game:GetService("CoreGui"):FindFirstChild("DevConsoleMaster") local w = d and d:FindFirstChild("DevConsoleWindow") print("  devconsole", d ~= nil, w and tostring(w.Visible) or "-") end)
-- Seam springs: visible prompt billboards
local CR = SAB.CRATE print("  logs", #(SAB.logAll or {}), "strip.n", T.strip.n, "tops stripped", T.tops.stripped, "PF.dropped", SAB.PF.dropped)
