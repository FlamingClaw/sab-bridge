--id:1796521508937
--to:all
local SAB = getgenv().SAB
local TM = SAB.TM
local CFG = SAB.CFG
local ws = SAB.S.plot and SAB.S.plot:FindFirstChild("WaxStations")
local L = {}
for _, st in ipairs(ws and ws:GetChildren() or {}) do
  local left = TM.left(st)
  local nm = "?"
  for _, d in ipairs(st:GetDescendants()) do if d:IsA("Model") and d.Name:find("Butter$") then nm = d.Name:gsub("Butter$", "") break end end
  L[#L + 1] = { n = tonumber(st.Name:match("%d+")) or 0, s = ("%s %s %s"):format(st.Name:match("%d+") or st.Name, nm, left and ("%dh%02dm"):format(left // 3600, (left % 3600) // 60) or "-") }
end
table.sort(L, function(a, b) return a.n < b.n end)
local o = {} for _, x in ipairs(L) do o[#o + 1] = x.s end
local mx = 0 for _, x in ipairs(L) do local h, m = x.s:match("(%d+)h(%d+)m") if h then mx = math.max(mx, h * 60 + m) end end
print(B.me, "longest", mx .. " min", "team now:", tostring(TM.current and TM.current()), "| TeamWax", tostring(CFG.TeamWax), "TeamMoney", tostring(CFG.TeamMoney or CFG.TeamIncome), "TeamGlaze", tostring(CFG.TeamGlaze), "| msg", tostring(TM.msg), "\n" .. table.concat(o, " | "))
