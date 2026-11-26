--id:1795716041060
--to:FlamedYou2
local G = getgenv()
local T = G.SAB_TEAM
local Cn = T.refreshClan()
local NR = G.SAB_NOROBUX or {}
local lines = {}
for _, l in ipairs(T.log) do if l:find("GUILD") or l:find("TRADE") or l:find("gave") or l:find("PETS") then lines[#lines + 1] = l end end
print(B.me, "guild", Cn.inClan and Cn.name or "none", Cn.done .. "/" .. Cn.n, "pts", Cn.points, "| g:", T.g.msg, "gives", T.g.gives, "buys", T.g.buys, "shop", T.g.bought, "| mode:", T.mode, "| robux blocked", NR.n, NR.last)
if Cn.open > 0 then print("  open:", table.concat(Cn.texts, "; ")) end
print("  pets:", T.pet.msg, "trades", T.pet.trades, "fused", T.pet.fused)
for i = math.max(1, #lines - 6), #lines do print("  ", lines[i]) end
