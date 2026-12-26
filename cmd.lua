--id:1798320717864
--to:o_oFlame3
local h=game:GetService("HttpService") local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local v=R:InvokeServer("state") local d=v.data.gw.derby
local names={} for _,p in ipairs(game.Players:GetPlayers()) do names[tostring(p.UserId)]=p.Name end
print(os.date("%H:%M:%S"),"score",d.score,"ends",d.endsAt)
for _,p in ipairs(d.points or {}) do print(names[tostring(p.u)] or "guildmate",h:JSONEncode({d=p.d,k=p.k})) end
local T=getgenv().SAB_TEAM print(B.me, T.dw.placed,T.dw.helped,T.dw.msg)
