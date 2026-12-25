--id:1798206595477
--to:PINKYSAYSG
local G=getgenv() local RS=game:GetService("ReplicatedStorage")
local EP=require(RS.Packages.ExpressivePrompts) local ups=debug.getupvalues(EP.Init)
local root for i,u in pairs(ups) do if type(u)=="table" and rawget(u,"Trove") and rawget(u,"InnerScope") then root=u end end
if not root then print(B.me,"no root") return end
local objs=rawget(root,"Trove")._objects local n,dead,live,other=0,0,0,0
for _,e in ipairs(objs) do n=n+1 local o=e[1] if type(o)=="table" and rawget(o,"InnerScope") then if rawget(o,"Trove")==nil then dead=dead+1 else live=live+1 end else other=other+1 end end
local prev=G.MEMROOT G.MEMROOT={t=os.clock(),dead=dead}
-- who depends on the shared Config values
local dep={} for k,v in pairs(EP.Config) do if type(v)=="table" then local ks={} for kk,vv in next,v do ks[#ks+1]=tostring(kk):sub(1,24)..":"..(type(vv)=="table" and "t"..(function() local c=0 for _ in next,vv do c=c+1 end return c end)() or type(vv)) end table.sort(ks) dep[#dep+1]=k.."{"..table.concat(ks,",").."}" end end
local St=game:GetService("Stats")
print(B.me,"root objects",n,"dead scopes",dead,"live",live,"other",other,"heap",math.floor(collectgarbage("count")/1024),"job min",math.floor(workspace.DistributedGameTime/60),prev and ("rate/min "..math.floor((dead-prev.dead)/(os.clock()-prev.t)*600)/10) or "")
local g=game.Players.LocalPlayer.PlayerGui:FindFirstChild("ExpressivePromptsGui") print("  prompt gui kids",g and #g:GetChildren(),"desc",g and #g:GetDescendants())
if B.me=="PINKYSAYSG" then print(dep[1],dep[2]) local cs=getconnections(game:GetService("ProximityPromptService").PromptShown) for _,c in ipairs(cs) do local a,s,l=pcall(debug.info,c.Function,"sl") print("  PromptShown listener",s,l,c.Enabled) end end
