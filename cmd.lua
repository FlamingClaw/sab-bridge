--id:1798245129568
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo) local O=getgenv().DWO local T,S=getgenv().SAB_TEAM,getgenv().SAB local a={} local now=os.time() local mn=math.max(1,(now-O.t0)/60)
for _,e in pairs(O.ids) do local i=SI[e.n] or {} local k=(e.n==T.BESTNAME or e.n:find("FrostedAnimal")) and "BEST" or tostring(i.rarity) a[k]=a[k] or {new=0,run=0,done=0,secs=0,help=0} local x=a[k] if not e.old then x.new=x.new+1 x.help=x.help+(e.h or 0) end if now-e.last<=3 then x.run=x.run+1 elseif not e.old then x.done=x.done+1 x.secs=x.secs+e.last-e.t end end
local s={} for k,x in pairs(a) do s[#s+1]=("%s run %d new %d done %d%s helps %d"):format(k,x.run,x.new,x.done,x.done>0 and (" avg %ds"):format(x.secs/x.done) or "",x.help) end
local h=0 for _,v in pairs(O.held) do h=h+v end
print(B.me,os.date("%H:%M:%S"),"v"..T.version,("%.1f min"):format(mn),"| pulls/min",("%.1f"):format((T.dp.pulls-(O.p1 or O.p0))/((now-(O.t1 or O.t0))/60)),"| hands full",math.floor(h/math.max(1,O.n)*100).."%","glaze team",math.floor(O.glz/math.max(1,O.n)*100).."%","| quest left",tostring(T.clan.left.stack),tostring(T.clan.left.rare),"stored",T.qs.stored,"\n    ",table.concat(s," ; "),"\n    ",T.dw and T.dw.msg or "",T.dw and tostring(T.dw.err) or "")
