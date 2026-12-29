--id:1798523261264
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local R=getgenv().PETPLAN local Q=getgenv().PETROLL
print("##",B.me,"run",R.run,"tot",math.floor(R.tot),"n",R.n,"idle avg",("%.2f"):format(R.idle/R.tot),"held",("%.2f"):format((R.held or 0)/R.tot),"sw",R.sw,"pulls",(R.pulls1 or getgenv().SAB_TEAM.dp.pulls)-R.pulls0,"pp",(R.pp1 or game.Players.LocalPlayer:GetAttribute("PetPullCount"))-R.pp0,("gl%.2f gi%.2f gh%.2f gw%.2f"):format(R.gl/R.tot,R.gi/R.tot,R.gh/R.tot,R.gw/R.tot))
local f={} for k,v in pairs(R.frac) do f[#f+1]={k,v} end table.sort(f,function(a,b) return a[2]>b[2] end) for i=1,math.min(9,#f) do f[i]=f[i][1].."="..("%.3f"):format(f[i][2]/R.tot) end print("F",table.concat(f," ",1,math.min(9,#f)))
local b={} for k,v in pairs(R.busyhist) do b[#b+1]=k..":"..("%.2f"):format(v/R.tot) end table.sort(b) print("B",table.concat(b," "))
for _,x in ipairs(R.pl) do print("P",x) end
for _,x in ipairs(R.fin) do print("E",x) end
for k,c in pairs(Q.c) do local s={} for r,n in pairs(c) do s[#s+1]=r.."="..n end print("R",k,table.concat(s," ")) end
print("S",table.concat(R.swt," ; "))
if B.me=="Trashgame6o9o" or B.me=="o_oFlame3" then for _,x in ipairs(R.spd) do print("V",x) end end
local dd=getgenv().SAB_TEAM.clan.derby print("score",dd and dd.score,os.date("%H:%M:%S"))
