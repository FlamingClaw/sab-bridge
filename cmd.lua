--id:1798204371130
--to:o_oFlame3,Trashgame6o9o,PINKYSAYSG
local G=getgenv() local SAB,T,LP=G.SAB,G.SAB_TEAM,game.Players.LocalPlayer
local FU,TM,PX=SAB.FU,SAB.TM,SAB.PX local o={} local function p(...) local t=table.pack(...) for i=1,t.n do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
local list,d=TM.teams()
for _,tm in ipairs(list) do local pets,n={}, {} for _,id in ipairs(tm.pets or {}) do for _,q in ipairs(d.pets) do if tostring(q.id)==tostring(id) then pets[#pets+1]=q n[#n+1]=(q.variant or "").." "..q.name end end end
 local s,soc=FU.stats(pets) p("team",tm.name,#pets,"glaze",s.glaze,"up",s.glazeUp,"inc",s.income,"wax",s.waxSpeed,"luck",s.luck,"|",table.concat(n,", ")) end
p("slots",d.slots)
local c={} for _,q in ipairs(d.pets) do local k,v=FU.value(q.name,q.variant or "") if k=="glaze" or k=="glazeUp" then local z=(q.variant or "").." "..q.name.."("..k.." "..v..")" c[z]=(c[z] or 0)+1 end end
for k,v in pairs(c) do p(" own",k,v) end
for _,g in ipairs({{.263,0},{.25,.25},{.25,.5},{.3,.5},{.3,.6},{0,0}}) do p(" gain",g[1],g[2],FU.glazeGain(g[1],g[2])) end
p("placed",SAB.S.placed,"bought",SAB.S.bought,"fin",TM.finished,"gl",TM.glazed,"up min",math.floor(((type(tick)=="function" and tick() or os.clock())-(SAB.S.t0 or SAB.S.started or 0))/60),"inc",LP:GetAttribute("IncomePerSecond"))
for _,w in ipairs(TM.waxes()) do p(" wx",w.st.Name,w.name,math.floor(w.ends-PX.srv())) end
local b=T and T.boostState p("boost",tostring(LP:GetAttribute("BoostBag")))
print(table.concat(o,"\n"))
