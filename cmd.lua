--id:1798204525920
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end
local G=getgenv() local RunS=game:GetService("RunService") local R={} G.MEMINST=R
task.spawn(function() local t=os.clock() local cls,own={},{}
 local function walk(root,label) local st={root} local n=0 while #st>0 do local x=st[#st] st[#st]=nil local ok,ch=pcall(function() return x:GetChildren() end) if ok then for i=1,#ch do st[#st+1]=ch[i] n=n+1 local c=ch[i].ClassName local k=label.."|"..c cls[k]=(cls[k] or 0)+1 end end if os.clock()-t>0.003 then RunS.Heartbeat:Wait() t=os.clock() end end own[label]=n end
 for _,s in ipairs(game:GetChildren()) do local ok,nm=pcall(function() return s.ClassName end) if ok and s~=workspace and nm~="ReplicatedStorage" and nm~="Players" then pcall(walk,s,nm) end end
 for _,c in ipairs(workspace:GetChildren()) do pcall(walk,c,"WS."..c.Name) end
 for _,c in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do pcall(walk,c,"RS."..c.Name) end
 for _,c in ipairs(game.Players.LocalPlayer:GetChildren()) do pcall(walk,c,"LP."..c.Name) end
 for _,p in ipairs(game.Players:GetPlayers()) do if p~=game.Players.LocalPlayer then pcall(walk,p,"P."..p.Name) end end
 R.own=own R.cls=cls R.done=true end)
