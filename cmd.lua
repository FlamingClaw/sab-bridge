--id:1798524887481
--to:PINKYSAYSG,Lightning_God121
local S,T=getgenv().SAB,getgenv().SAB_TEAM local L=S.S.logAll or S.logAll or {} local b,p,m=0,0,0 local bh,ph={}, {}
for _,l in ipairs(L) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) local h=l:match("BOUGHT.* via (%a+)") if h then b=b+1 bh[h]=(bh[h] or 0)+1 end h=l:match("WAXED.* via (%a+)") if h then p=p+1 ph[h]=(ph[h] or 0)+1 end if l:find("did not go through") then m=m+1 end if l:find("UI ERR") or l:find("attempt to") then print("ERR",l:sub(1,200)) end end
local function j(t) local o={} for k,v in pairs(t) do o[#o+1]=k.."="..v end return table.concat(o,",") end
print(B.me,"churn",S.VERSION,"team",T.version,"bought",b,j(bh),"placed",p,j(ph),"missed",m,"mem",S.S.zap and j({buy=tostring(S.S.zap.buy),place=tostring(S.S.zap.place)}))
