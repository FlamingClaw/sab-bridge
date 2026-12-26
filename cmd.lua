--id:1798276879092
--to:o_oFlame3
local h=game:GetService("HttpService") local G=getgenv() local T=G.SAB_TEAM
local H=G.SAB_DERBYHIST local z=H.list[#H.list]
local ids={} for _,x in ipairs(T.clan.derby.standings) do ids[tostring(x.id or x.nm)]=x.nm end
for _,p in ipairs(H.list) do local s={} for k,v in pairs(p.oth) do s[#s+1]=(ids[k] or k).."="..v end table.sort(s) print("H",p.t,p.own,"w",p.w,table.concat(s," ")) end
local ok,n,why=pcall(T.derbyWaxNeed,T.clan.derby,H,os.time(),5,false) print("need",tostring(n),why,"left h",(H.ends-os.time())/3600)
print("can",T.derbyWaxCan())
local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local dd=v.data.gw.derby
print("NOW",os.time(),"score",dd.score,"xp",v.data.clan.xp,"weekly",h:JSONEncode(v.data.weekly))
print("PTS",h:JSONEncode(dd.points)) local s="" for _,x in ipairs(dd.standings) do s=s..x.nm.."="..x.s.." " end print("ST",s)
for _,f in ipairs(listfiles("SAB")) do print("F",f) end
