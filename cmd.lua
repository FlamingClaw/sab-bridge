--id:1798232363490
--to:FlamedYou2,PINKYSAYSG
local G=getgenv() local O,T,S=G.DWO,G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer local now=os.time() local m=(now-O.t0)/60
local free=0 local a={} for id,e in pairs(O.ids) do local k=e.n a[k]=a[k] or {placed=0,run=0,done=0,secs=0,full=0,tf=0,main=0} local x=a[k] if not e.old then x.placed=x.placed+1 end if now-e.last<=3 then x.run=x.run+1 elseif not e.old then x.done=x.done+1 x.secs=x.secs+(e.last-e.t) end if e.full and not e.old then x.full=x.full+1 x.tf=x.tf+(e.full-e.t) end if e.main and not e.old then x.main=x.main+1 end end
print(B.me,("v%s %.1f min | pulls/min %.1f | glaze team %.0f%% | fps %s | mode %s"):format(T.version,m,(T.dp.pulls-(O.p1 or O.p0))/((now-(O.t1 or O.t0))/60),O.glz/math.max(1,O.n)*100,tostring(S.PF.fps),tostring(T.mode):sub(1,150)))
for k,x in pairs(a) do print("   ",k,"running",x.run,"placed",x.placed,"done",x.done,x.done>0 and ("avg %.0fs"):format(x.secs/x.done) or "","3 helps",x.full,x.full>0 and ("after %.0fs"):format(x.tf/x.full) or "","main helped",x.main) end
local h={} for k,v in pairs(O.held) do h[#h+1]=k.."="..v.."s" end print("   held:",table.concat(h," "))
if T.dw then print("   dw:",T.dw.msg,"n",T.dw.n,"tier",T.dw.tier,"err",tostring(T.dw.err),"can",tostring(T.dw.can)) end
