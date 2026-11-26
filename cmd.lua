--id:1795723987238
--to:all
local SAB = getgenv().SAB
local Players = game:GetService("Players")
local plots = workspace:FindFirstChild("Plots")
local now = workspace:GetServerTimeNow()
local names = {}
for _, p in ipairs(Players:GetPlayers()) do names[p.UserId] = p.Name end
if B.me == "o_oFlame3" then
  local sum = {}
  for _, plot in ipairs(plots and plots:GetChildren() or {}) do
    local ws = plot:FindFirstChild("WaxStations")
    for _, st in ipairs(ws and ws:GetChildren() or {}) do
      if st:GetAttribute("HasSquishy") then
        local owner = names[st:GetAttribute("PourOwner")] or tostring(st:GetAttribute("PourOwner"))
        local left = (st:GetAttribute("PourEnd") or 0) - now
        local h = 0 for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do h = h + 1 end
        local s = sum[owner] or { n = 0, full = 0, long = 0, short = 0, missed = 0, under10 = 0, hel = {} }
        sum[owner] = s
        s.n = s.n + 1
        if st:GetAttribute("PourFull") then s.full = s.full + 1 end
        if not st:GetAttribute("PourLong") then s.short = s.short + 1 end
        if left < 600 then s.under10 = s.under10 + 1 end
        s.hel[h] = (s.hel[h] or 0) + 1
        if st:GetAttribute("PourLong") and not st:GetAttribute("PourFull") and left > 600 then s.missed = s.missed + 1 end
      end
    end
  end
  for o, s in pairs(sum) do
    local hl = {} for k, v in pairs(s.hel) do hl[#hl+1] = k .. "helps:" .. v end table.sort(hl)
    print("PLOT", o, "waxes", s.n, "| at the 30% cap", s.full, "| short (not helpable)", s.short, "| <10 min", s.under10, "| helpable now", s.missed, "|", table.concat(hl, " "))
  end
end
local HX, C = SAB.HX, SAB.CFG
print(B.me, "Help", tostring(C.Help), "GhostHelps", tostring(C.GhostHelps), "HelpGuild", tostring(C.HelpGuild), "| helped", HX.n, "| msg:", tostring(HX.msg):sub(1, 90), "| fails", HX.fails, "| seated", tostring(SAB.CF and SAB.CF.seat and SAB.CF.seat() ~= nil), "| campfire cfg", tostring(C.Campfire))
