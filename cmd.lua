--id:1798119316847
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local St = game:GetService("Stats")
local SAB = getgenv().SAB
local o = {}
for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok, v = pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v > 6 then o[#o + 1] = { t.Name, v } end end
table.sort(o, function(a, b) return a[2] > b[2] end)
local s = {} for i = 1, math.min(12, #o) do s[i] = o[i][1] .. "=" .. math.floor(o[i][2]) end
local function cnt(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end
local PF = SAB.PF
local inst = 0 pcall(function() inst = St.InstanceCount end)
print(B.me, os.date("%H:%M:%S"), "up", math.floor((tick() - SAB.S.boot) / 60), "total", math.floor(St:GetTotalMemoryUsageMb()), "gc", math.floor(gcinfo() / 1024), "inst", inst, "|", table.concat(s, " "), "| unseen", cnt(PF.unseen), "bb", cnt(PF.bb), "fx", cnt(PF.fx), "quiet", cnt(PF.quiet), "calmed", #PF.calmed, "dropped", PF.dropped, "ws", #workspace:GetChildren())
