--id:1798203960466
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end
local RS=game:GetService("ReplicatedStorage") local P=RS.Packages
local o={} for _,d in ipairs(P:GetChildren()) do o[#o+1]=d.Name..":"..d.ClassName end print("Packages",table.concat(o," "))
local s=P:FindFirstChild("Seam") if s then local o={} for _,d in ipairs(s:GetDescendants()) do if d:IsA("LuaSourceContainer") then o[#o+1]=d:GetFullName():gsub("ReplicatedStorage.Packages.Seam.","") end end print("Seam",table.concat(o," ")) end
-- who refers to it: scripts by source
local hits={} local n=0
local G=getgenv()
local dc=decompile
local cand={} for _,root in ipairs({RS,game.Players.LocalPlayer.PlayerScripts,game:GetService("ReplicatedFirst"),game:GetService("StarterPlayer"),game.Players.LocalPlayer.PlayerGui}) do for _,d in ipairs(root:GetDescendants()) do if (d:IsA("ModuleScript") or d:IsA("LocalScript")) and not d:IsDescendantOf(P) and not d:GetFullName():find("PlayerScripts.LocalScript",1,true) then cand[#cand+1]=d end end end
for _,d in ipairs(cand) do o[#o+1]=d:GetFullName() end
print("scripts outside main tree",#cand)
local seen={} for _,d in ipairs(cand) do local f=d:GetFullName() if not f:find("ReplicatedStorage.Modules",1,true) then seen[#seen+1]=f end end print(table.concat(seen,"\n"):sub(1,5000))
-- seam scope sample: what properties/instances its tables hold
local L=getgc(true) local sc for i=#L,1,-1 do local x=L[i] if type(x)=="table" and rawget(x,"InnerScope") and rawget(x,"ScopedObjects") then sc=x break end end L=nil
if sc then local n=0 for k,v in next,sc.ScopedObjects do n=n+1 if n<=31 then local ks={} if type(v)=="table" then for kk,vv in next,v do local t=typeof(vv) ks[#ks+1]=tostring(kk):sub(1,20).."="..(t=="Instance" and vv:GetFullName() or (t=="string" or t=="number" or t=="boolean") and tostring(vv):sub(1,60) or t) end end print("  ",tostring(k):sub(1,20),typeof(v),table.concat(ks," "):sub(1,260)) end end end
