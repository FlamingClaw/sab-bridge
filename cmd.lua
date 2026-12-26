--id:1798323757357
--to:all
-- listens 100 s only: what lands on this account's pad
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo)
local P0=LP:GetAttribute("PetPullCount") local d0=tonumber(T.clan.derbyMine) or 0 local h0,p0=T.dw.helped,T.dw.placed
local R=game:GetService("ReplicatedStorage").Remotes local n,c,b=0,{},0 local arg
local cn=R.SquishyRollAnimation.OnClientEvent:Connect(function(...) n=n+1 for _,x in ipairs({...}) do local nm=type(x)=="string" and x or type(x)=="table" and (x.name or x.Name or x.result) or typeof(x)=="Instance" and x.Name or nil if nm and SI[nm] then local r=SI[nm].rarity c[r]=(c[r] or 0)+1 if nm:find("FireNoodles") then b=b+1 end break end end arg=arg or {...} end)
local t0=os.clock() task.wait(100) cn:Disconnect() local m=(os.clock()-t0)/60
local o={} for k,v in pairs(c) do o[#o+1]=k.."="..v end table.sort(o)
local as={} for i,x in pairs(arg or {}) do as[#as+1]=typeof(x)..":"..tostring(x):sub(1,30) end
print(B.me,os.date("%H:%M:%S"),("rolls/min %.1f"):format(n/m),"pullcount/min",("%.1f"):format(((LP:GetAttribute("PetPullCount") or 0)-(P0 or 0))/m),"FN",b,"helped+",T.dw.helped-h0,"placed+",T.dw.placed-p0,"camp",tostring(workspace:FindFirstChild("NightSeats")~=nil),table.concat(o," "),"args",table.concat(as,","))
