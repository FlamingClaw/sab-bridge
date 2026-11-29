--id:1795943861674
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local C = SAB.CFG
local F = T.fill
local w = {} for k in pairs(C.WaxOk or {}) do w[#w + 1] = k end
local bring = {}
for _, s in ipairs(T.peers()) do if s.fresh and s.holding and s.holding ~= "" then bring[#bring + 1] = s.name .. ":" .. tostring(s.holding) end end
print(B.me, "wants", tostring(T.mainWantsBest()), "| fill", F.best, F.cap, F.entries, "at", math.floor(os.clock() - F.at), "s ago | WaxOk", table.concat(w, ","),
  "| held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")), "| peers holding", table.concat(bring, ","), "| mode", tostring(T.mode),
  "| limPause", tostring(T.feed.limPause), "| lim", tostring(T.lim and T.lim.msg))
