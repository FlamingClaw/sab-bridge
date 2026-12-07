--id:1796665787027
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local ct = {} for k, v in pairs(SAB.CFG.CrateTicks or {}) do if v then ct[#ct + 1] = k end end
local txt = readfile("SAB/configs/acct_" .. LP.Name .. ".txt")
local L = {} for i = 1, #T.log do local s = tostring(T.log[i]) if s:find("crate ticks") or s:find("stop rarity") or s:find("stuck") then L[#L + 1] = s:sub(10, 90) end end
print(B.me, "job", game.JobId:sub(1, 8), "| players", #game.Players:GetPlayers(), "| ticks:", table.concat(ct, ","), "| saved K:", (txt:match("K|%-\n(.-)\n[A-Z]|") or txt:match("K|[^\n]*") or "?"):gsub("\n", ","), "| rules", tostring(LP:GetAttribute("AutoRollRules")), "stop", tostring(LP:GetAttribute("AutoRollStop")), "| ", table.concat(L, " / "))
