--id:1796900876403
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
pcall(SAB.saveConfig)
local ok, txt = pcall(readfile, "SAB/configs/acct_" .. LP.Name .. ".txt")
local g = ok and txt:match("GuildXpBuy[^\n]*") or "?"
local mem = ok and txt:match("MemLimit[^\n]*") or "?"
local k = ok and txt:match("\nK|[^\n]*") or "?"
local seen = {} for kk, n in pairs(T.ask.seen) do seen[#seen+1] = kk .. "=" .. n end
print(B.me, "saved", ok, "| bool line has GuildXpBuy:", tostring(ok and txt:find("GuildXpBuy") ~= nil), "| cfg", tostring(SAB.CFG.GuildXpBuy), "| mem", mem, "| crates", tostring(k):gsub("\n", ""), "| asks seen", table.concat(seen, ","):sub(1, 200))
