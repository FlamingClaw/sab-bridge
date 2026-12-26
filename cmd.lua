--id:1798276903866
--to:o_oFlame3,FlamedYou2
local h=game:GetService("HttpService") local G=getgenv() local T=G.SAB_TEAM
for _,f in ipairs({"SAB/derbyhist_seed.txt","SAB/team_health.txt"}) do local ok,b=pcall(readfile,f) print("FILE",f,ok and b:sub(1,1500)) end
local seen,n={},0 local function scan(t,d) if d>3 or seen[t] or n>40 then return end seen[t]=true for k,x in pairs(t) do if type(x)=="table" then if rawget(x,"place") and rawget(x,"kind")=="derby" then n=n+1 print("CARD",h:JSONEncode(x):sub(1,900)) end scan(x,d+1) end end end
pcall(function() scan(T.clan,0) end)
pcall(function() if getgc then local c=0 for _,x in ipairs(getgc(true)) do if type(x)=="table" and rawget(x,"week")==2972 and (rawget(x,"place") or rawget(x,"move")) then c=c+1 if c<4 then print("GC",h:JSONEncode(x):sub(1,900)) end end end print("gc cards",c) end end)
local s="" for _,p in ipairs(T.peers()) do s=s..p.name.." gpts="..tostring(p.gpts).." d="..tostring(p.derby or p.dpts).." | " end print("PEERS",s)
local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local dd=v.data.gw.derby
print("NOW",os.time(),"score",dd.score,"weekly",v.data.weekly.rank) print("PTS",h:JSONEncode(dd.points)) local s="" for _,x in ipairs(dd.standings) do s=s..x.nm.."="..x.s.." " end print("ST",s)
