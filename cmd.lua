--id:1798577734925
--to:o_oFlame3
local h=game:GetService("HttpService") local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=v.data.gw.derby
local names={} for _,p in ipairs(game.Players:GetPlayers()) do names[tostring(p.UserId)]=p.Name end
print("PTS",os.date("%H:%M:%S"),os.time(),"n",#(d.points or {}))
for _,p in ipairs(d.points or {}) do print("P",names[tostring(p.u)] or "-",(h:JSONEncode(p)):sub(1,200)) end
