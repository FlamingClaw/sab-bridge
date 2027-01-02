--id:1798926230513
--to:all
local LP=game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage") local T=getgenv().SAB_TEAM
local d={} pcall(function() local R=LP:GetAttribute("Discovered") if R then d[1]=tostring(R):sub(1,80) end end)
local sl={} pcall(function() for _,x in ipairs(workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))].WaxStations:GetChildren()) do local n for k,v in pairs(x:GetAttributes()) do if tostring(v):find("Butter") then n=tostring(v) end end if n then sl[n]=(sl[n] or 0)+1 end end end)
local o={} for k,v in pairs(sl) do o[#o+1]=k..":"..v end table.sort(o)
print(B.me,"LuckRange",tostring(LP:GetAttribute("LuckRange")),"tierRank",tostring(T.tierRank),"tierNew",tostring(T.tierNew),"locked",tostring(T.tierLocked()),"soon",tostring(T.tierSoon()),"waxing",table.concat(o,","))
