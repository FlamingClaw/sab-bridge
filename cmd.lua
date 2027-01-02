--id:1798894611625
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local O=getgenv().WHO local S=getgenv().SAB.S local HX=getgenv().SAB.HX local T=getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
local m=O.dt/60 local n={old=0,new=0} local fin,tot,hs,hn,fh,durH,durN,nH,nN,ht,hk=0,0,0,0,{[0]=0,0,0,0,0,0,0},0,0,0,0,{0,0,0,0,0,0},{0,0,0,0,0,0} local base={} local leg,placed=0,0 local lefts={}
for p,r in pairs(O.P) do local L=T.maybeDerbyWax(r.nm) if L then
 if not r.old then placed=placed+1 lefts[#lefts+1]=math.floor(r.left0) for k,h in pairs(r.h) do ht[k]=(ht[k] or 0)+(h[1]-r.t) hk[k]=(hk[k] or 0)+1 end if r.left0<650 then hs=hs+1 else hn=hn+1 end end
 if r.last<O.dt-2 then fin=fin+1 fh[#r.h]=(fh[#r.h] or 0)+1 if not r.old then local d=r.last-r.t if r.left0<650 then durH=durH+d nH=nH+1 else durN=durN+d nN=nN+1 end end end end end
table.sort(lefts)
print(B.me,T.role,"min",("%.2f"):format(m),"done",tostring(O.done),"samples",O.n,"leg finished",fin,"helps at finish",table.concat({fh[0],fh[1],fh[2],fh[3],fh[4] or 0},"/"),"placed",placed,"headstart",hs,"no",hn,"dur hs",("%.0f(%d)"):format(durH/math.max(1,nH),nH),"dur no",("%.0f(%d)"):format(durN/math.max(1,nN),nN))
local a={} for k=1,3 do a[k]=("h%d %.1fs"):format(k,ht[k]/math.max(1,hk[k])) end print("help delay",table.concat(a," "),"left0",table.concat(lefts," "))
table.sort(O.gaps) local gs=0 for _,g in ipairs(O.gaps) do gs=gs+g end
print("idle stations avg",("%.2f"):format(O.idleS/O.dt),"gaps n",#O.gaps,"avg",("%.1f"):format(gs/math.max(1,#O.gaps)),"median",("%.1f"):format(O.gaps[math.max(1,math.ceil(#O.gaps/2))] or 0),"max",("%.0f"):format(O.gaps[#O.gaps] or 0),"rolls/min",("%.1f"):format(((LP:GetAttribute("PetPullCount") or 0)-O.pp0)/((os.clock()-O.t0)/60)),"helps given/min",("%.1f"):format((HX.n-O.hx0)/((os.clock()-O.t0)/60)),"waits",(HX.waits or 0)-O.w0,"backlog avg",("%.2f"):format(O.bl/math.max(1,O.bn)))
local function top(t,lab,c) local l={} for k,v in pairs(t) do l[#l+1]={k,v} end table.sort(l,function(x,y) return x[2]>y[2] end) local s={} for i=1,math.min(c,#l) do s[i]=("%s %.0f%%"):format(l[i][1]:sub(1,44),100*l[i][2]/(lab=="ACT" and O.dt or math.max(.01,O.idleS))) end print(lab,table.concat(s," ; ")) end
top(O.act,"ACT",9) top(O.idle,"IDLE",7)
local P=getgenv().SAB.TM.placeTeam() local pd=game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData")) local on={} for _,i in ipairs(pd.equipped or {}) do on[tostring(i)]=1 end local w={} for _,x in ipairs(pd.pets or {}) do if on[tostring(x.id)] then w[#w+1]=(x.variant or "").." "..x.name end end print("worn",table.concat(w,", "),"| wax team",P,"| HS attr",tostring(LP:GetAttribute("PetHeadStart")),tostring(LP:GetAttribute("PetSocialHeadStart")))
if T.role=="main" and O.d1 then local mm=(O.dt1-O.dt0)/60 for _,p in ipairs(game.Players:GetPlayers()) do local a,b=O.d0[tostring(p.UserId)],O.d1[tostring(p.UserId)] if a and b then local s="" for k,v in pairs(b) do s=s..k.."="..("%.1f"):format((v-(a[k] or 0))/mm).." " end print("PTS",p.Name,s) end end local nn=0 for _ in pairs(O.d1) do nn=nn+1 end print("guild members in derby list",nn,"players here",#game.Players:GetPlayers()) end
