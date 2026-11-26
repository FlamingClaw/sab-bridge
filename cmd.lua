--id:1795687921772
--to:all
local G = getgenv(); local SAB = G.SAB; local T = G.SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
local a = LP:GetAttributes()
local st = select(2, pcall(function() return game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state") end))
local q = {}
for _, x in ipairs(type(st)=="table" and st.quests or {}) do if not x.claimed then q[#q+1] = ("%s %d/%d%s"):format(x.id, x.progress or 0, x.goal or 0, x.done and " D" or "") end end
local mv = LP:FindFirstChild("MoneyValue")
print(B.me, "| players", #game:GetService("Players"):GetPlayers(), "job", game.JobId:sub(1,8), "| boost", a.FriendBoost, "| CHURN", SAB and SAB.S.running, "| team", T and ("v" .. T.version .. " " .. tostring(T.mode)) or "NO", "| robux guard", G.SAB_NOROBUX and G.SAB_NOROBUX.n or "NO")
print("  cash %.3g", mv and mv.Value, "| stations", a.WaxStations, "| floors", SAB and SAB.S.plot and SAB.S.plot:GetAttribute("FloorsUnlocked"), "| best", a.BestRarity, "| up", T and T.up and (T.up.bought .. " " .. T.up.msg))
if type(st)=="table" then print("  pass rank", st.rank, "pts", st.points, "| open:", #q > 0 and table.concat(q, ", ") or "none") end
