--id:1798894637673
--to:all
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local n,first,last=0,nil,nil local c={}
for _,l in ipairs(SAB.logAll or {}) do local s=tostring(l) n=n+1 first=first or s:sub(1,8) last=s:sub(1,8) local k=s:sub(10):gsub("%d+","#"):sub(1,46) c[k]=(c[k] or 0)+1 end
local L={} for k,v in pairs(c) do L[#L+1]={k,v} end table.sort(L,function(a,b) return a[2]>b[2] end)
local o={} for i=1,8 do if L[i] then o[i]=L[i][2].."x "..L[i][1] end end
print(B.me,"logAll",n,first,last,table.concat(o," | "))
if T.role=="main" then
 local U=T.unstick print(" pulls",U.pulls,"upS",math.floor(os.clock()-T.loadedAt),"paused",tostring(game.Players.LocalPlayer:GetAttribute("AutoRollPaused")),"AROn",tostring(game.Players.LocalPlayer:GetAttribute("AutoRollOn")))
 -- watch the main 60 s: time the pad holds something, Auto Roll paused, farm paused
 local LP=game.Players.LocalPlayer local P=SAB.S.plot local t0=os.clock() local pa,pad,st,k,rolls=0,0,0,0,0 local prev
 while os.clock()-t0<60 do task.wait(0.25) k=k+1 if LP:GetAttribute("AutoRollPaused") then pa=pa+1 end local m=P and P:FindFirstChild("RolledSquishy") local it=m and m:GetChildren()[1] if it then pad=pad+1 end if it~=prev and it then rolls=rolls+1 end prev=it if not SAB.S.running then st=st+1 end end
 print((" 60s: paused %d%% pad busy %d%% farm held %d%% butters seen %d pulls now %d"):format(pa/k*100,pad/k*100,st/k*100,rolls,U.pulls))
end
