--id:1795679459730
--to:Lightning_God121
local T = getgenv().SAB_TEAM
local P = T.refreshPass()
local st = game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state")
local q = {} for _, x in ipairs(st.quests) do q[#q+1] = ("%s %d/%d%s"):format(x.id, x.progress, x.goal, x.claimed and " c" or (x.done and " D" or "")) end
print(B.me, "open", P.open, "live", P.live, "points", P.points, "|", table.concat(q, ", "), "| mode", T.mode)
