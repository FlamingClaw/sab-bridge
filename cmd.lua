--id:1797299607100
--to:o_oFlame3
local R = game.ReplicatedStorage.Remotes.ClanRequest
local function get() local ok, r = pcall(function() return R:InvokeServer("gw", "top") end) return ok and r.data or nil end
local a = get()
local s1 = {} for _, row in ipairs(a.rows) do s1[row.nm] = row.s end
local t0 = os.clock()
task.wait(300)
local b = get()
local dt = (os.clock() - t0) / 60
local o = {}
for i, row in ipairs(b.rows) do if i <= 30 then o[#o+1] = i .. "|" .. row.nm .. "|" .. row.s .. "|" .. string.format("%.0f", (row.s - (s1[row.nm] or row.s)) / dt) end end
print(B.me, "dt", string.format("%.2f", dt), "now", os.time(), "\n" .. table.concat(o, "\n"))
