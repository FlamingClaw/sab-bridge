--id:1798152170369
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G = getgenv() local SAB, T = G.SAB, G.SAB_TEAM local plr = game.Players.LocalPlayer
local St, RunS = game:GetService("Stats"), game:GetService("RunService")
local at = {}
local function sample() local c = SAB.TM.cur or "?" for _, k in ipairs({ "PetSocialWax", "PetSocialIncome", "PetSocialLuck" }) do local v = plr:GetAttribute(k) if v then local kk = c .. "." .. k:sub(10) at[kk] = math.max(at[kk] or 0, math.floor(v * 100) / 100) end end end
local last, lp, pullN, pullS, othN, othS, drop, lo, hi = gcinfo(), T.dp and T.dp.lastAt, 0, 0, 0, 0, 0, 1e12, 0
local skip, tmax = 0, 0
local c = RunS.Heartbeat:Connect(function()
  local g = gcinfo() local d = g - last last = g lo = math.min(lo, g) hi = math.max(hi, g)
  local p = T.dp and T.dp.lastAt
  if d < -300 then drop = drop + 1 else
    if p ~= lp then pullN = pullN + 1 pullS = pullS + d else othN = othN + 1 othS = othS + d end end
  lp = p sample()
  tmax = math.max(tmax, St:GetTotalMemoryUsageMb())
end)
task.wait(75) c:Disconnect()
local o = {} for k, v in pairs(at) do o[#o + 1] = k .. "=" .. v end table.sort(o)
local s = 0 for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok, v = pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok then s = s + v end end
print(B.me, os.date("%H:%M:%S"), ("gc lo %d hi %d MB, falls %d | KB/frame with a pull %.0f (n=%d), without %.0f (n=%d) | total max %d, sum of tags %d |"):format(lo / 1024, hi / 1024, drop, pullS / math.max(1, pullN), pullN, othS / math.max(1, othN), othN, tmax, s), table.concat(o, " "))
