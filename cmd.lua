--id:1795644717431
--to:PINKYSAYSG,Lightning_God121
local G = getgenv(); local SAB = G.SAB
local LP = game:GetService("Players").LocalPlayer
local P = {} for _, p in ipairs(game:GetService("Players"):GetPlayers()) do P[#P+1] = p.Name end
local tg = select(2, pcall(function() return game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state") end))
local q = {}
for _, x in ipairs(type(tg)=="table" and tg.quests or {}) do if not x.claimed then q[#q+1] = ("%s %d/%d%s"):format(x.id, x.progress or 0, x.goal or 0, x.done and " DONE" or "") end end
print(B.me, "| boost", LP:GetAttribute("FriendBoost"), "| job", game.JobId:sub(1,8), "| players", #P, "| altboot", G.SAB_ALT_BOOT and "yes" or "NO")
if SAB then print("CHURN running", SAB.S.running, "rejoinBlocked", SAB.S.rejoining, "Help", SAB.CFG.Help, "MemLimit", SAB.CFG.MemLimit, "mem", math.floor(SAB.PF.mem or 0), "fps", math.floor(SAB.PF.fps or 0)) else print("CHURN NOT LOADED") end
if type(tg)=="table" then print("pass rank", tg.rank, "points", tg.points, "bonusReady", tg.bonusReady, "open:", #q > 0 and table.concat(q, ", ") or "none") end
if SAB then print("help:", SAB.HX.msg) local L = SAB.logAll for i = math.max(1, #L - 5), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end end
